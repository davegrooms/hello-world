unit MainForm;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants,
  System.Classes, System.IOUtils, System.Types, System.StrUtils,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls,
  Vcl.ExtCtrls, Vcl.FileCtrl, Vcl.ComCtrls;

type
  TSyncStats = record
    FilesCopied: Integer;
    FilesSkipped: Integer;
    FilesDeleted: Integer;
    DirsCreated: Integer;
    DirsDeleted: Integer;
    Errors: Integer;
  end;

  TfrmMain = class(TForm)
    pnlTop: TPanel;
    lblSource: TLabel;
    edtSource: TEdit;
    btnBrowseSource: TButton;
    lblDest: TLabel;
    edtDest: TEdit;
    btnBrowseDest: TButton;
    grpOptions: TGroupBox;
    chkRecursive: TCheckBox;
    chkOnlyNewer: TCheckBox;
    chkMirror: TCheckBox;
    chkDryRun: TCheckBox;
    pnlBottom: TPanel;
    btnSync: TButton;
    btnClear: TButton;
    pbProgress: TProgressBar;
    lblStatus: TLabel;
    memLog: TMemo;
    dlgFolder: TFileOpenDialog;
    procedure btnBrowseSourceClick(Sender: TObject);
    procedure btnBrowseDestClick(Sender: TObject);
    procedure btnSyncClick(Sender: TObject);
    procedure btnClearClick(Sender: TObject);
    procedure chkMirrorClick(Sender: TObject);
  private
    FStats: TSyncStats;
    procedure Log(const Msg: string);
    function PickFolder(const Caption: string; var Path: string): Boolean;
    procedure SyncDirectory(const SourceDir, DestDir: string);
    procedure MirrorExtras(const SourceDir, DestDir: string);
    function ShouldCopy(const SrcFile, DstFile: string): Boolean;
    procedure CopyOne(const SrcFile, DstFile: string);
    procedure EnsureDir(const Dir: string);
  end;

var
  frmMain: TfrmMain;

implementation

{$R *.dfm}

procedure TfrmMain.Log(const Msg: string);
begin
  memLog.Lines.Add(FormatDateTime('hh:nn:ss', Now) + '  ' + Msg);
end;

function TfrmMain.PickFolder(const Caption: string; var Path: string): Boolean;
var
  Selected: string;
begin
  Selected := Path;
  Result := SelectDirectory(Caption, '', Selected,
    [sdNewUI, sdShowEdit, sdNewFolder]);
  if Result then
    Path := Selected;
end;

procedure TfrmMain.btnBrowseSourceClick(Sender: TObject);
var
  Path: string;
begin
  Path := edtSource.Text;
  if PickFolder('Select source folder', Path) then
    edtSource.Text := Path;
end;

procedure TfrmMain.btnBrowseDestClick(Sender: TObject);
var
  Path: string;
begin
  Path := edtDest.Text;
  if PickFolder('Select destination folder', Path) then
    edtDest.Text := Path;
end;

procedure TfrmMain.btnClearClick(Sender: TObject);
begin
  memLog.Clear;
end;

procedure TfrmMain.chkMirrorClick(Sender: TObject);
begin
  // Mirror only makes sense with recursive enabled
  if chkMirror.Checked then
    chkRecursive.Checked := True;
end;

procedure TfrmMain.EnsureDir(const Dir: string);
begin
  if TDirectory.Exists(Dir) then
    Exit;
  if chkDryRun.Checked then
  begin
    Log('[DRY] mkdir ' + Dir);
  end
  else
  begin
    TDirectory.CreateDirectory(Dir);
    Log('mkdir ' + Dir);
  end;
  Inc(FStats.DirsCreated);
end;

function TfrmMain.ShouldCopy(const SrcFile, DstFile: string): Boolean;
var
  SrcTime, DstTime: TDateTime;
  SrcSize, DstSize: Int64;
begin
  if not TFile.Exists(DstFile) then
    Exit(True);

  if not chkOnlyNewer.Checked then
    Exit(True);

  SrcTime := TFile.GetLastWriteTime(SrcFile);
  DstTime := TFile.GetLastWriteTime(DstFile);
  SrcSize := TFile.GetSize(SrcFile);
  DstSize := TFile.GetSize(DstFile);

  // Copy when source is newer, or sizes differ (handles clock-equal but changed files)
  Result := (SrcTime > DstTime) or (SrcSize <> DstSize);
end;

procedure TfrmMain.CopyOne(const SrcFile, DstFile: string);
begin
  try
    if chkDryRun.Checked then
    begin
      Log('[DRY] copy ' + SrcFile + ' -> ' + DstFile);
    end
    else
    begin
      EnsureDir(TPath.GetDirectoryName(DstFile));
      TFile.Copy(SrcFile, DstFile, True);
      Log('copy ' + SrcFile + ' -> ' + DstFile);
    end;
    Inc(FStats.FilesCopied);
  except
    on E: Exception do
    begin
      Log('ERROR copying ' + SrcFile + ': ' + E.Message);
      Inc(FStats.Errors);
    end;
  end;
end;

procedure TfrmMain.SyncDirectory(const SourceDir, DestDir: string);
var
  Files, Dirs: TStringDynArray;
  SrcFile, DstFile, SrcSub, DstSub, Name: string;
begin
  EnsureDir(DestDir);

  Files := TDirectory.GetFiles(SourceDir);
  for SrcFile in Files do
  begin
    Name := TPath.GetFileName(SrcFile);
    DstFile := TPath.Combine(DestDir, Name);
    if ShouldCopy(SrcFile, DstFile) then
      CopyOne(SrcFile, DstFile)
    else
    begin
      Inc(FStats.FilesSkipped);
    end;
    pbProgress.StepIt;
    Application.ProcessMessages;
  end;

  if chkRecursive.Checked then
  begin
    Dirs := TDirectory.GetDirectories(SourceDir);
    for SrcSub in Dirs do
    begin
      Name := TPath.GetFileName(SrcSub);
      DstSub := TPath.Combine(DestDir, Name);
      SyncDirectory(SrcSub, DstSub);
    end;
  end;
end;

procedure TfrmMain.MirrorExtras(const SourceDir, DestDir: string);
var
  Files, Dirs: TStringDynArray;
  DstFile, DstSub, SrcCheck, Name: string;
begin
  if not TDirectory.Exists(DestDir) then
    Exit;

  Files := TDirectory.GetFiles(DestDir);
  for DstFile in Files do
  begin
    Name := TPath.GetFileName(DstFile);
    SrcCheck := TPath.Combine(SourceDir, Name);
    if not TFile.Exists(SrcCheck) then
    begin
      try
        if chkDryRun.Checked then
          Log('[DRY] delete ' + DstFile)
        else
        begin
          TFile.Delete(DstFile);
          Log('delete ' + DstFile);
        end;
        Inc(FStats.FilesDeleted);
      except
        on E: Exception do
        begin
          Log('ERROR deleting ' + DstFile + ': ' + E.Message);
          Inc(FStats.Errors);
        end;
      end;
    end;
  end;

  Dirs := TDirectory.GetDirectories(DestDir);
  for DstSub in Dirs do
  begin
    Name := TPath.GetFileName(DstSub);
    SrcCheck := TPath.Combine(SourceDir, Name);
    if TDirectory.Exists(SrcCheck) then
      MirrorExtras(SrcCheck, DstSub)
    else
    begin
      try
        if chkDryRun.Checked then
          Log('[DRY] rmdir ' + DstSub)
        else
        begin
          TDirectory.Delete(DstSub, True);
          Log('rmdir ' + DstSub);
        end;
        Inc(FStats.DirsDeleted);
      except
        on E: Exception do
        begin
          Log('ERROR removing ' + DstSub + ': ' + E.Message);
          Inc(FStats.Errors);
        end;
      end;
    end;
  end;
end;

procedure TfrmMain.btnSyncClick(Sender: TObject);
var
  Source, Dest: string;
  TotalFiles: Integer;
  StartTime: TDateTime;
begin
  Source := Trim(edtSource.Text);
  Dest := Trim(edtDest.Text);

  if (Source = '') or not TDirectory.Exists(Source) then
  begin
    MessageDlg('Please choose a valid source folder.', mtWarning, [mbOK], 0);
    Exit;
  end;
  if Dest = '' then
  begin
    MessageDlg('Please choose a destination folder.', mtWarning, [mbOK], 0);
    Exit;
  end;
  if SameText(IncludeTrailingPathDelimiter(Source),
              IncludeTrailingPathDelimiter(Dest)) then
  begin
    MessageDlg('Source and destination must differ.', mtWarning, [mbOK], 0);
    Exit;
  end;

  FStats := Default(TSyncStats);
  StartTime := Now;
  btnSync.Enabled := False;
  try
    if chkRecursive.Checked then
      TotalFiles := Length(TDirectory.GetFiles(Source, '*',
        TSearchOption.soAllDirectories))
    else
      TotalFiles := Length(TDirectory.GetFiles(Source));

    pbProgress.Position := 0;
    pbProgress.Max := Max(TotalFiles, 1);
    lblStatus.Caption := Format('Syncing %d file(s)...', [TotalFiles]);
    Log('--- Sync started ---');
    if chkDryRun.Checked then
      Log('Dry-run mode: no changes will be written.');

    SyncDirectory(Source, Dest);

    if chkMirror.Checked then
    begin
      Log('Mirror: removing items not in source...');
      MirrorExtras(Source, Dest);
    end;

    pbProgress.Position := pbProgress.Max;
    lblStatus.Caption := Format(
      'Done. Copied=%d  Skipped=%d  Deleted=%d  Dirs+=%d  Dirs-=%d  Errors=%d  (%.2fs)',
      [FStats.FilesCopied, FStats.FilesSkipped, FStats.FilesDeleted,
       FStats.DirsCreated, FStats.DirsDeleted, FStats.Errors,
       (Now - StartTime) * 86400]);
    Log(lblStatus.Caption);
    Log('--- Sync finished ---');
  finally
    btnSync.Enabled := True;
  end;
end;

end.

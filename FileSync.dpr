program FileSync;

uses
  Vcl.Forms,
  MainForm in 'MainForm.pas' {frmMain};

{$R *.res}

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.Title := 'File Sync';
  Application.CreateForm(TfrmMain, frmMain);
  Application.Run;
end.

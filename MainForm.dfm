object frmMain: TfrmMain
  Left = 0
  Top = 0
  Caption = 'File Sync'
  ClientHeight = 520
  ClientWidth = 720
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poScreenCenter
  TextHeight = 15
  object pnlTop: TPanel
    Left = 0
    Top = 0
    Width = 720
    Height = 160
    Align = alTop
    BevelOuter = bvNone
    TabOrder = 0
    object lblSource: TLabel
      Left = 16
      Top = 16
      Width = 80
      Height = 15
      Caption = 'Source folder:'
    end
    object lblDest: TLabel
      Left = 16
      Top = 56
      Width = 102
      Height = 15
      Caption = 'Destination folder:'
    end
    object edtSource: TEdit
      Left = 136
      Top = 13
      Width = 470
      Height = 23
      TabOrder = 0
    end
    object btnBrowseSource: TButton
      Left = 614
      Top = 11
      Width = 90
      Height = 27
      Caption = 'Browse...'
      TabOrder = 1
      OnClick = btnBrowseSourceClick
    end
    object edtDest: TEdit
      Left = 136
      Top = 53
      Width = 470
      Height = 23
      TabOrder = 2
    end
    object btnBrowseDest: TButton
      Left = 614
      Top = 51
      Width = 90
      Height = 27
      Caption = 'Browse...'
      TabOrder = 3
      OnClick = btnBrowseDestClick
    end
    object grpOptions: TGroupBox
      Left = 16
      Top = 88
      Width = 688
      Height = 65
      Caption = 'Options'
      TabOrder = 4
      object chkRecursive: TCheckBox
        Left = 16
        Top = 28
        Width = 130
        Height = 17
        Caption = 'Recurse subfolders'
        Checked = True
        State = cbChecked
        TabOrder = 0
      end
      object chkOnlyNewer: TCheckBox
        Left = 160
        Top = 28
        Width = 180
        Height = 17
        Caption = 'Copy only newer/changed'
        Checked = True
        State = cbChecked
        TabOrder = 1
      end
      object chkMirror: TCheckBox
        Left = 360
        Top = 28
        Width = 170
        Height = 17
        Caption = 'Mirror (delete extras)'
        TabOrder = 2
        OnClick = chkMirrorClick
      end
      object chkDryRun: TCheckBox
        Left = 540
        Top = 28
        Width = 130
        Height = 17
        Caption = 'Dry run (preview)'
        TabOrder = 3
      end
    end
  end
  object pnlBottom: TPanel
    Left = 0
    Top = 472
    Width = 720
    Height = 48
    Align = alBottom
    BevelOuter = bvNone
    TabOrder = 1
    object lblStatus: TLabel
      Left = 16
      Top = 28
      Width = 36
      Height = 15
      Caption = 'Ready.'
    end
    object btnSync: TButton
      Left = 524
      Top = 10
      Width = 90
      Height = 30
      Caption = 'Sync'
      Default = True
      TabOrder = 0
      OnClick = btnSyncClick
    end
    object btnClear: TButton
      Left = 620
      Top = 10
      Width = 84
      Height = 30
      Caption = 'Clear log'
      TabOrder = 1
      OnClick = btnClearClick
    end
    object pbProgress: TProgressBar
      Left = 16
      Top = 8
      Width = 500
      Height = 16
      TabOrder = 2
    end
  end
  object memLog: TMemo
    Left = 0
    Top = 160
    Width = 720
    Height = 312
    Align = alClient
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -12
    Font.Name = 'Consolas'
    Font.Style = []
    ParentFont = False
    ReadOnly = True
    ScrollBars = ssVertical
    TabOrder = 2
  end
  object dlgFolder: TFileOpenDialog
    FavoriteLinks = <>
    FileTypes = <>
    Options = [fdoPickFolders, fdoForceFileSystem, fdoPathMustExist]
    Left = 656
    Top = 480
  end
end

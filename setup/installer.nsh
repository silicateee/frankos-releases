!macro customWelcomePage
  !define MUI_WELCOMEPAGE_TITLE "Install FrankOS for Windows"
  !define MUI_WELCOMEPAGE_TEXT "FrankOS compares the prices stores show you and confuses the trackers that build a profile of you.$\r$\n$\r$\nSetup downloads a small part of FrankOS, so stay connected to the internet.$\r$\n$\r$\nThis is an unofficial Windows version. It isn't made or supported by FrankOS's original author."
  !insertmacro MUI_PAGE_WELCOME
!macroend

; Always installs for the current user, which needs no administrator rights.
!macro customInstallMode
  StrCpy $isForceCurrentInstall "1"
!macroend

; FrankOS.exe runs assemble.js as plain Node.js while this variable is set.
!macro customInstall
  frankosAssemble:
  SetDetailsPrint both
  DetailPrint "Downloading FrankOS..."
  System::Call 'kernel32::SetEnvironmentVariable(t "ELECTRON_RUN_AS_NODE", t "1")'
  nsExec::ExecToLog '"$INSTDIR\${APP_EXECUTABLE_FILENAME}" "$INSTDIR\resources\app\setup\assemble.js"'
  Pop $0
  System::Call 'kernel32::SetEnvironmentVariable(t "ELECTRON_RUN_AS_NODE", p 0)'
  ${If} $0 != 0
    MessageBox MB_RETRYCANCEL|MB_ICONEXCLAMATION "FrankOS could not be downloaded. Check your internet connection and try again." /SD IDCANCEL IDRETRY frankosAssemble
    ; Don't leave half an app behind, but never remove it during an update.
    ${IfNot} ${isUpdated}
      ExecWait '"$INSTDIR\${UNINSTALL_FILENAME}" /S /currentuser _?=$INSTDIR'
      SetOutPath "$TEMP"
      RMDir /r "$INSTDIR"
    ${EndIf}
    SetErrorLevel 2
    Quit
  ${EndIf}
!macroend

!macro customUnInstall
  ${IfNot} ${isUpdated}
    Delete "$LOCALAPPDATA\FrankOS\base.bin"
    RMDir "$LOCALAPPDATA\FrankOS"
  ${EndIf}
!macroend

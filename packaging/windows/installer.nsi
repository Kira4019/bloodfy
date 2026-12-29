Unicode true
Name "Bloodfy"
OutFile "${OUTPUT}"
InstallDir "$LOCALAPPDATA\Programs\Bloodfy"
RequestExecutionLevel user

Page instfiles
UninstPage uninstConfirm
UninstPage instfiles

Section
    SetOutPath "$INSTDIR"
    File /r "${PAYLOAD}\*"
    CreateDirectory "$SMPROGRAMS\Bloodfy"
    CreateShortcut "$SMPROGRAMS\Bloodfy\Bloodfy.lnk" "$INSTDIR\Bloodfy.exe"
    WriteUninstaller "$INSTDIR\Uninstall.exe"
    WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\Bloodfy" "DisplayName" "Bloodfy"
    WriteRegStr HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\Bloodfy" "UninstallString" '"$INSTDIR\Uninstall.exe"'
SectionEnd

Section "Uninstall"
    Delete "$SMPROGRAMS\Bloodfy\Bloodfy.lnk"
    RMDir "$SMPROGRAMS\Bloodfy"
    DeleteRegKey HKCU "Software\Microsoft\Windows\CurrentVersion\Uninstall\Bloodfy"
    Delete "$INSTDIR\Uninstall.exe"
    Delete "$INSTDIR\Bloodfy.exe"
    Delete "$INSTDIR\ffmpeg.exe"
    Delete "$INSTDIR\*.dll"
    Delete "$INSTDIR\etc\fonts\fonts.conf"
    RMDir "$INSTDIR\etc\fonts"
    RMDir "$INSTDIR\etc"
    RMDir /r "$INSTDIR\share"
    RMDir "$INSTDIR"
SectionEnd

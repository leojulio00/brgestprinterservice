; Inno Setup Script para o instalador do "BRGest Printer Service"
;
; Este script irá:
; - Instalar o seu serviço de impressão na pasta de programas.
; - Configurar o serviço para iniciar automaticamente com o Windows.
; - Adicionar uma entrada no "Adicionar ou Remover Programas".

[Setup]
; Informações básicas do seu aplicativo
AppName=BRGest Printer Service
AppVersion=1.0
AppPublisher=Sua Empresa
DefaultDirName={autopf}\BRGest Printer Service
DefaultGroupName=BRGest Printer Service
OutputDir=.\
OutputBaseFilename=BRGest_Printer_Service_Installer
Compression=lzma
SolidCompression=yes
WizardStyle=modern
UninstallDisplayIcon={app}\BRGest Printer Service.exe
; Garante que o instalador sempre solicite privilégios de administrador
PrivilegesRequired=admin

; Define o arquivo executável que será instalado
[Files]
Source: "dist\BRGest Printer Service.exe"; DestDir: "{app}"; Flags: ignoreversion

; Tarefas que o usuário pode selecionar durante a instalação
[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked

; Atalhos no menu Iniciar e desktop
[Icons]
; Atalho no menu Iniciar e desktop
Name: "{group}\BRGest Printer Service"; Filename: "{app}\BRGest Printer Service.exe"
Name: "{autodesktop}\BRGest Printer Service"; Filename: "{app}\BRGest Printer Service.exe"; Tasks: desktopicon
; Adiciona o atalho na pasta de inicialização do usuário (método nativo do Inno Setup)
Name: "{userstartup}\BRGest Printer Service"; Filename: "{app}\BRGest Printer Service.exe"

; Configurações que serão executadas após a instalação
[Run]
; Estratégia 1: Tarefa Agendada (o método mais robusto)
; A sintaxe foi simplificada. O próprio Inno Setup fará a conversão para que o comando funcione.
Filename: "{sys}\schtasks.exe"; Parameters: "/CREATE /TN ""BRGest Printer Service"" /TR ""{app}\BRGest Printer Service.exe"" /SC ONLOGON /RL HIGHEST /F"; Flags: runhidden; StatusMsg: "Configurando serviço de inicialização...";

; Inicia o serviço imediatamente após a instalação.
; O "nowait" é crucial para que o instalador não espere o serviço terminar.
Filename: "{app}\BRGest Printer Service.exe"; Description: "Iniciar o serviço de impressão"; Flags: postinstall runhidden nowait

[UninstallRun]
; Remove a tarefa agendada
Filename: "{sys}\schtasks.exe"; Parameters: "/DELETE /TN ""BRGest Printer Service"" /F"; Flags: runhidden; StatusMsg: "Removendo serviço de inicialização...";
; 
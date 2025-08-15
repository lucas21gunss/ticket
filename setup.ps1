# Ticket Management System - Setup Script (PowerShell)
# Este script automatiza a instalação e configuração do sistema em ambiente Windows

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

Write-Host "`n🎫 Ticket Management System - Setup`n" -ForegroundColor Cyan
Write-Host "==================================`n" -ForegroundColor Cyan

# Cores para output
$Red = "`e[0;31m`"
$Green = "`e[0;32m`"
$Yellow = "`e[1;33m`"
$Blue = "`e[0;34m`"
$NoColor = "`e[0m`"

# Função para imprimir mensagens coloridas
function Print-Status {
    param ([string]$Message)
    Write-Host "$($Blue)[INFO]$($NoColor) $Message"
}

function Print-Success {
    param ([string]$Message)
    Write-Host "$($Green)[SUCCESS]$($NoColor) $Message"
}

function Print-Warning {
    param ([string]$Message)
    Write-Host "$($Yellow)[WARNING]$($NoColor) $Message"
}

function Print-Error {
    param ([string]$Message)
    Write-Host "$($Red)[ERROR]$($NoColor) $Message"
}

# Verificar se está a correr como Administrador
if (-not ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")) {
    Print-Error "Este script deve ser executado como Administrador. Por favor, execute o PowerShell como Administrador e tente novamente."
    exit 1
}

# Função para instalar dependências
function Install-Dependencies {
    Print-Status "A verificar e instalar dependências do sistema..."

    # Python
    if (-not (Get-Command python -ErrorAction SilentlyContinue)) {
        Print-Warning "Python não encontrado. Por favor, instale Python 3.11+ de https://www.python.org/downloads/windows/ e adicione-o ao PATH."
        Read-Host "Pressione Enter para continuar depois de instalar Python..."
    }

    # Node.js
    if (-not (Get-Command node -ErrorAction SilentlyContinue)) {
        Print-Warning "Node.js não encontrado. Por favor, instale Node.js 18+ de https://nodejs.org/en/download/."
        Read-Host "Pressione Enter para continuar depois de instalar Node.js..."
    }

    # Git
    if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
        Print-Warning "Git não encontrado. Por favor, instale Git de https://git-scm.com/download/win."
        Read-Host "Pressione Enter para continuar depois de instalar Git..."
    }

    # PostgreSQL
    if (-not (Get-Service -Name "postgresql*" -ErrorAction SilentlyContinue)) {
        Print-Warning "PostgreSQL não encontrado. Por favor, instale PostgreSQL 12+ de https://www.postgresql.org/download/windows/."
        Read-Host "Pressione Enter para continuar depois de instalar PostgreSQL..."
    }

    Print-Success "Verificação de dependências concluída. Certifique-se de que todas as dependências estão instaladas e no PATH."
}

# Função para configurar PostgreSQL
function Setup-PostgreSQL {
    Print-Status "A configurar PostgreSQL..."

    # Iniciar serviço PostgreSQL
    Print-Status "A iniciar serviço PostgreSQL..."
    Get-Service -Name "postgresql*" | Start-Service -ErrorAction SilentlyContinue
    Start-Sleep -Seconds 5 # Dar tempo para o serviço iniciar

    # Verificar se o serviço está a correr
    if (-not (Get-Service -Name "postgresql*" | Where-Object {$_.Status -eq 'Running'})) {
        Print-Error "Serviço PostgreSQL não iniciou. Por favor, inicie-o manualmente e tente novamente."
        exit 1
    }

    Print-Status "A criar base de dados e utilizador..."
    $PsqlPath = Get-Command psql -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Source
    if (-not $PsqlPath) {
        Print-Error "psql não encontrado. Certifique-se de que o PostgreSQL está instalado e o psql está no PATH."
        exit 1
    }

    # Tentar criar DB e utilizador. Se já existirem, os comandos falharão mas o script continuará.
    try {
        & $PsqlPath -U postgres -c "CREATE DATABASE ticket_management;" -ErrorAction SilentlyContinue
        & $PsqlPath -U postgres -c "CREATE USER ticket_user WITH PASSWORD 'ticket_password';" -ErrorAction SilentlyContinue
        & $PsqlPath -U postgres -c "GRANT ALL PRIVILEGES ON DATABASE ticket_management TO ticket_user;" -ErrorAction SilentlyContinue
        Print-Success "Base de dados e utilizador PostgreSQL configurados (ou já existiam)."
    } catch {
        Print-Warning "Não foi possível criar a base de dados ou o utilizador (podem já existir). Erro: $($_.Exception.Message)"
    }
}

# Função para configurar backend
function Setup-Backend {
    Print-Status "A configurar backend Python..."

    # Criar ambiente virtual
    python -m venv venv
    .\venv\Scripts\activate.ps1

    # Atualizar pip
    pip install --upgrade pip

    # Instalar dependências
    pip install -r requirements.txt

    # Gerar chave secreta
    $SecretKey = ([System.Guid]::NewGuid().ToString() + [System.Guid]::NewGuid().ToString()).Replace("-", "")

    # Criar ficheiro .env
    $EnvContent = @"
DATABASE_URL=postgresql://ticket_user:ticket_password@localhost/ticket_management
SECRET_KEY=$SecretKey
FLASK_ENV=development
CORS_ORIGINS=http://localhost:5173,http://localhost:3000
"@
    Set-Content -Path ".\.env" -Value $EnvContent

    Print-Success "Backend configurado."
}

# Função para configurar frontend
function Setup-Frontend {
    Print-Status "A configurar frontend React..."

    Push-Location "frontend"

    # Instalar dependências
    npm install

    Pop-Location

    Print-Success "Frontend configurado."
}

# Função para inicializar base de dados
function Initialize-Database {
    Print-Status "A inicializar base de dados..."

    .\venv\Scripts\activate.ps1
    Push-Location "src"

    # Executar aplicação brevemente para criar tabelas
    # Usamos Start-Process e Wait-Process para simular o timeout do bash
    $process = Start-Process -FilePath "python" -ArgumentList "main.py" -NoNewWindow -PassThru
    $process | Wait-Process -Timeout 10 -ErrorAction SilentlyContinue
    if (-not $process.HasExited) {
        $process | Stop-Process -Force
    }

    Pop-Location

    Print-Success "Base de dados inicializada (tabelas e utilizadores demo criados)."
}

# Função para verificar instalação
function Verify-Installation {
    Print-Status "A verificar instalação..."

    # Verificar se PostgreSQL está a funcionar
    if (-not (Get-Service -Name "postgresql*" | Where-Object {$_.Status -eq 'Running'})) {
        Print-Error "PostgreSQL não está a responder."
        return $false
    }

    # Verificar se a base de dados existe
    $PsqlPath = Get-Command psql -ErrorAction SilentlyContinue | Select-Object -ExpandProperty Source
    if (-not $PsqlPath) {
        Print-Error "psql não encontrado para verificar a base de dados."
        return $false
    }
    try {
        & $PsqlPath -U ticket_user -d ticket_management -c "SELECT 1;" | Out-Null
    } catch {
        Print-Error "Não foi possível conectar à base de dados 'ticket_management'. Erro: $($_.Exception.Message)"
        return $false
    }

    # Verificar dependências Python
    .\venv\Scripts\activate.ps1
    try {
        python -c "import flask, sqlalchemy, psycopg2" | Out-Null
    } catch {
        Print-Error "Dependências Python em falta ou ambiente virtual não ativado."
        return $false
    }

    # Verificar dependências Node.js
    if (-not (Test-Path ".\frontend\node_modules")) {
        Print-Error "Dependências Node.js em falta na pasta frontend."
        return $false
    }

    Print-Success "Verificação concluída com sucesso."
    return $true
}

# Função para criar scripts de arranque
function Create-StartupScripts {
    Print-Status "A criar scripts de arranque..."

    # Script para iniciar backend
    $BackendScriptContent = @"
@echo off
cd /d "%~dp0"
call .\venv\Scripts\activate.bat
cd src
echo 🚀 A iniciar backend Flask...
python main.py
"@
    Set-Content -Path ".\start_backend.bat" -Value $BackendScriptContent

    # Script para iniciar frontend
    $FrontendScriptContent = @"
@echo off
cd /d "%~dp0\frontend"
echo 🚀 A iniciar frontend React...
npm run dev
"@
    Set-Content -Path ".\start_frontend.bat" -Value $FrontendScriptContent

    # Script para iniciar ambos
    $StartAllScriptContent = @"
@echo off
cd /d "%~dp0"

echo 🎫 A iniciar Ticket Management System...

start "Backend" cmd /c call .\start_backend.bat

REM Aguardar backend iniciar
timeout /t 5 /nobreak >nul

start "Frontend" cmd /c call .\start_frontend.bat

echo. 
echo ✅ Sistema iniciado!
echo 📊 Frontend: http://localhost:5173
echo 🔧 Backend API: http://localhost:5000
echo. 
echo Utilizadores demo:
echo   Admin: admin / admin123
echo   Analytics: analyst1 / analyst123
echo   Requester: requester1 / requester123
echo. 
echo Pressione Ctrl+C para parar...

pause >nul
"@
    Set-Content -Path ".\start_all.bat" -Value $StartAllScriptContent

    Print-Success "Scripts de arranque criados (.bat)."
}

# Função principal
function Main {
    Print-Status "A iniciar instalação..."

    # Verificar se já existe instalação
    if ((Test-Path "venv") -and (Test-Path "frontend\node_modules")) {
        Print-Warning "Instalação existente detectada."
        $Confirm = Read-Host "Deseja reinstalar? (y/N)"
        if ($Confirm -notmatch "^[yY]$") {
            Print-Status "Instalação cancelada."
            exit 0
        }
        Print-Status "A remover instalação anterior..."
        Remove-Item -Recurse -Force "venv", "frontend\node_modules", ".env", "start_backend.bat", "start_frontend.bat", "start_all.bat" -ErrorAction SilentlyContinue
    }

    # Executar passos de instalação
    Install-Dependencies
    Setup-PostgreSQL
    Setup-Backend
    Setup-Frontend
    Initialize-Database
    Create-StartupScripts
    
    if (Verify-Installation) {
        Print-Success "`n🎉 Instalação concluída com sucesso!`n"
        Write-Host "Para iniciar o sistema:`n" -ForegroundColor Green
        Write-Host "  .\start_all.bat`n" -ForegroundColor Green
        Write-Host "Ou iniciar componentes separadamente:`n" -ForegroundColor Green
        Write-Host "  .\start_backend.bat   # Backend Flask`n" -ForegroundColor Green
        Write-Host "  .\start_frontend.bat  # Frontend React`n" -ForegroundColor Green
        Write-Host "URLs:`n" -ForegroundColor Green
        Write-Host "  Frontend: http://localhost:5173`n" -ForegroundColor Green
        Write-Host "  Backend:  http://localhost:5000`n" -ForegroundColor Green
        Write-Host "Utilizadores demo:`n" -ForegroundColor Green
        Write-Host "  Admin:     admin / admin123`n" -ForegroundColor Green
        Write-Host "  Analytics: analyst1 / analyst123`n" -ForegroundColor Green
        Write-Host "  Requester: requester1 / requester123`n" -ForegroundColor Green
        Print-Status "Consulte README.md e INSTALL_WINDOWS.md para mais informações."
    } else {
        Print-Error "`n❌ Instalação falhou. Por favor, verifique os erros acima e consulte INSTALL_WINDOWS.md para troubleshooting.`n"
    }
}

# Executar função principal
Main



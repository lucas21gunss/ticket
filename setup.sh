#!/bin/bash

# Ticket Management System - Setup Script
# Este script automatiza a instalação e configuração do sistema

set -e  # Sair em caso de erro

echo "🎫 Ticket Management System - Setup"
echo "=================================="

# Cores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Função para imprimir mensagens coloridas
print_status() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Verificar se está a correr como root
if [[ $EUID -eq 0 ]]; then
   print_error "Este script não deve ser executado como root"
   exit 1
fi

# Detectar sistema operativo
if [[ "$OSTYPE" == "linux-gnu"* ]]; then
    if command -v apt-get &> /dev/null; then
        OS="ubuntu"
    elif command -v yum &> /dev/null; then
        OS="centos"
    else
        print_error "Sistema Linux não suportado"
        exit 1
    fi
elif [[ "$OSTYPE" == "darwin"* ]]; then
    OS="macos"
else
    print_error "Sistema operativo não suportado: $OSTYPE"
    exit 1
fi

print_status "Sistema detectado: $OS"

# Função para instalar dependências
install_dependencies() {
    print_status "A instalar dependências do sistema..."
    
    case $OS in
        "ubuntu")
            sudo apt update
            sudo apt install -y python3 python3-pip python3-venv nodejs npm postgresql postgresql-contrib curl
            ;;
        "centos")
            sudo yum update -y
            sudo yum install -y python3 python3-pip nodejs npm postgresql postgresql-server curl
            sudo postgresql-setup initdb
            ;;
        "macos")
            if ! command -v brew &> /dev/null; then
                print_error "Homebrew não encontrado. Instale em https://brew.sh/"
                exit 1
            fi
            brew install python3 node postgresql
            ;;
    esac
    
    print_success "Dependências instaladas"
}

# Função para configurar PostgreSQL
setup_postgresql() {
    print_status "A configurar PostgreSQL..."
    
    # Iniciar serviço PostgreSQL
    case $OS in
        "ubuntu")
            sudo systemctl start postgresql
            sudo systemctl enable postgresql
            ;;
        "centos")
            sudo systemctl start postgresql
            sudo systemctl enable postgresql
            ;;
        "macos")
            brew services start postgresql
            ;;
    esac
    
    # Aguardar PostgreSQL iniciar
    sleep 3
    
    # Criar base de dados e utilizador
    print_status "A criar base de dados..."
    
    sudo -u postgres psql << EOF
CREATE DATABASE ticket_management;
CREATE USER ticket_user WITH PASSWORD 'ticket_password';
GRANT ALL PRIVILEGES ON DATABASE ticket_management TO ticket_user;
\q
EOF
    
    print_success "PostgreSQL configurado"
}

# Função para configurar backend
setup_backend() {
    print_status "A configurar backend Python..."
    
    # Criar ambiente virtual
    python3 -m venv venv
    source venv/bin/activate
    
    # Atualizar pip
    pip install --upgrade pip
    
    # Instalar dependências
    pip install -r requirements.txt
    
    # Gerar chave secreta
    SECRET_KEY=$(python3 -c "import secrets; print(secrets.token_hex(32))")
    
    # Criar ficheiro .env
    cat > .env << EOF
DATABASE_URL=postgresql://ticket_user:ticket_password@localhost/ticket_management
SECRET_KEY=$SECRET_KEY
FLASK_ENV=development
CORS_ORIGINS=http://localhost:5173,http://localhost:3000
EOF
    
    print_success "Backend configurado"
}

# Função para configurar frontend
setup_frontend() {
    print_status "A configurar frontend React..."
    
    cd frontend
    
    # Instalar dependências
    npm install
    
    cd ..
    
    print_success "Frontend configurado"
}

# Função para inicializar base de dados
initialize_database() {
    print_status "A inicializar base de dados..."
    
    source venv/bin/activate
    cd src
    
    # Executar aplicação brevemente para criar tabelas
    timeout 10s python main.py || true
    
    cd ..
    
    print_success "Base de dados inicializada"
}

# Função para verificar instalação
verify_installation() {
    print_status "A verificar instalação..."
    
    # Verificar se PostgreSQL está a funcionar
    if ! pg_isready -h localhost -p 5432 > /dev/null 2>&1; then
        print_error "PostgreSQL não está a responder"
        return 1
    fi
    
    # Verificar se a base de dados existe
    if ! psql -U ticket_user -d ticket_management -c "SELECT 1;" > /dev/null 2>&1; then
        print_error "Não foi possível conectar à base de dados"
        return 1
    fi
    
    # Verificar dependências Python
    source venv/bin/activate
    if ! python -c "import flask, sqlalchemy, psycopg2" > /dev/null 2>&1; then
        print_error "Dependências Python em falta"
        return 1
    fi
    
    # Verificar dependências Node.js
    cd frontend
    if [ ! -d "node_modules" ]; then
        print_error "Dependências Node.js em falta"
        return 1
    fi
    cd ..
    
    print_success "Verificação concluída com sucesso"
}

# Função para criar scripts de arranque
create_startup_scripts() {
    print_status "A criar scripts de arranque..."
    
    # Script para iniciar backend
    cat > start_backend.sh << 'EOF'
#!/bin/bash
cd "$(dirname "$0")"
source venv/bin/activate
cd src
echo "🚀 A iniciar backend Flask..."
python main.py
EOF
    
    # Script para iniciar frontend
    cat > start_frontend.sh << 'EOF'
#!/bin/bash
cd "$(dirname "$0")/frontend"
echo "🚀 A iniciar frontend React..."
npm run dev
EOF
    
    # Script para iniciar ambos
    cat > start_all.sh << 'EOF'
#!/bin/bash
cd "$(dirname "$0")"

echo "🎫 A iniciar Ticket Management System..."

# Iniciar backend em background
./start_backend.sh &
BACKEND_PID=$!

# Aguardar backend iniciar
sleep 5

# Iniciar frontend
./start_frontend.sh &
FRONTEND_PID=$!

echo "✅ Sistema iniciado!"
echo "📊 Frontend: http://localhost:5173"
echo "🔧 Backend API: http://localhost:5000"
echo ""
echo "Utilizadores demo:"
echo "  Admin: admin / admin123"
echo "  Analytics: analyst1 / analyst123"
echo "  Requester: requester1 / requester123"
echo ""
echo "Pressione Ctrl+C para parar..."

# Aguardar sinal de interrupção
trap "kill $BACKEND_PID $FRONTEND_PID; exit" INT
wait
EOF
    
    # Tornar scripts executáveis
    chmod +x start_backend.sh start_frontend.sh start_all.sh
    
    print_success "Scripts de arranque criados"
}

# Função principal
main() {
    echo ""
    print_status "A iniciar instalação..."
    echo ""
    
    # Verificar se já existe instalação
    if [ -d "venv" ] && [ -d "frontend/node_modules" ]; then
        print_warning "Instalação existente detectada"
        read -p "Deseja reinstalar? (y/N): " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            print_status "Instalação cancelada"
            exit 0
        fi
        print_status "A remover instalação anterior..."
        rm -rf venv frontend/node_modules .env
    fi
    
    # Executar passos de instalação
    install_dependencies
    setup_postgresql
    setup_backend
    setup_frontend
    initialize_database
    create_startup_scripts
    verify_installation
    
    echo ""
    print_success "🎉 Instalação concluída com sucesso!"
    echo ""
    echo "Para iniciar o sistema:"
    echo "  ./start_all.sh"
    echo ""
    echo "Ou iniciar componentes separadamente:"
    echo "  ./start_backend.sh   # Backend Flask"
    echo "  ./start_frontend.sh  # Frontend React"
    echo ""
    echo "URLs:"
    echo "  Frontend: http://localhost:5173"
    echo "  Backend:  http://localhost:5000"
    echo ""
    echo "Utilizadores demo:"
    echo "  Admin:     admin / admin123"
    echo "  Analytics: analyst1 / analyst123"
    echo "  Requester: requester1 / requester123"
    echo ""
    print_status "Consulte README.md para mais informações"
}

# Executar função principal
main "$@"


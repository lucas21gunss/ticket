# Guia de Instalação Rápida

## Instalação Automática (Recomendado)

Execute o script de instalação automática:

```bash
chmod +x setup.sh
./setup.sh
```

## Instalação Manual

### 1. Pré-requisitos
```bash
# Ubuntu/Debian
sudo apt update
sudo apt install python3 python3-pip python3-venv nodejs npm postgresql postgresql-contrib

# CentOS/RHEL
sudo yum install python3 python3-pip nodejs npm postgresql postgresql-server

# macOS (com Homebrew)
brew install python3 node postgresql
```

### 2. Configurar PostgreSQL
```bash
# Iniciar serviço
sudo systemctl start postgresql
sudo systemctl enable postgresql

# Criar base de dados
sudo -u postgres psql << EOF
CREATE DATABASE ticket_management;
CREATE USER ticket_user WITH PASSWORD 'ticket_password';
GRANT ALL PRIVILEGES ON DATABASE ticket_management TO ticket_user;
\q
EOF
```

### 3. Configurar Backend
```bash
# Criar ambiente virtual
python3 -m venv venv
source venv/bin/activate

# Instalar dependências
pip install -r requirements.txt

# Configurar variáveis de ambiente
cat > .env << EOF
DATABASE_URL=postgresql://ticket_user:ticket_password@localhost/ticket_management
SECRET_KEY=$(python3 -c "import secrets; print(secrets.token_hex(32))")
FLASK_ENV=development
EOF
```

### 4. Configurar Frontend
```bash
cd frontend
npm install
cd ..
```

### 5. Inicializar Sistema
```bash
# Iniciar backend (terminal 1)
cd src
source ../venv/bin/activate
python main.py

# Iniciar frontend (terminal 2)
cd frontend
npm run dev
```

### 6. Aceder ao Sistema
- Frontend: http://localhost:5173
- Backend API: http://localhost:5000

### Utilizadores Demo
- **Admin**: admin / admin123
- **Analytics**: analyst1 / analyst123  
- **Requester**: requester1 / requester123

## Verificação da Instalação

Execute os seguintes comandos para verificar se tudo está a funcionar:

```bash
# Verificar backend
curl http://localhost:5000/api/auth/check-session

# Verificar frontend
curl http://localhost:5173

# Verificar base de dados
psql -U ticket_user -d ticket_management -c "SELECT COUNT(*) FROM users;"
```

## Resolução de Problemas

### PostgreSQL não inicia
```bash
sudo systemctl status postgresql
sudo journalctl -u postgresql
```

### Erro de permissões Python
```bash
sudo chown -R $USER:$USER venv/
```

### Porta em uso
```bash
# Verificar processos
lsof -i :5000
lsof -i :5173

# Matar processos
sudo kill -9 $(lsof -t -i:5000)
```

### Dependências em falta
```bash
# Backend
source venv/bin/activate
pip install -r requirements.txt

# Frontend
cd frontend
npm install
```

## Próximos Passos

1. Aceda ao sistema em http://localhost:5173
2. Faça login com uma das contas demo
3. Explore as funcionalidades
4. Configure utilizadores reais
5. Personalize conforme necessário

Para mais detalhes, consulte o README.md principal.


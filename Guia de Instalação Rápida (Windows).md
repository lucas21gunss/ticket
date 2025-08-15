# Guia de Instalação Rápida (Windows)

## Instalação Automática (Recomendado)

Execute o script de instalação automática no PowerShell como Administrador:

```powershell
Set-ExecutionPolicy RemoteSigned -Scope CurrentUser -Force
.\setup.ps1
```

## Instalação Manual

### 1. Pré-requisitos

- **Python 3.11 ou superior**: Faça o download e instale a partir de [python.org](https://www.python.org/downloads/windows/). Certifique-se de adicionar o Python ao PATH durante a instalação.
- **Node.js 18 ou superior**: Faça o download e instale a partir de [nodejs.org](https://nodejs.org/en/download/).
- **PostgreSQL 12 ou superior**: Faça o download e instale a partir de [postgresql.org](https://www.postgresql.org/download/windows/). Durante a instalação, anote a password do utilizador `postgres`.
- **Git**: Faça o download e instale a partir de [git-scm.com](https://git-scm.com/download/win).

### 2. Clonar o Repositório

Abra o `Command Prompt` ou `PowerShell` e execute:

```cmd
git clone <repository-url>
cd ticket-management-system
```

### 3. Configuração da Base de Dados

#### Criar Base de Dados e Utilizador

Abra o `pgAdmin` (instalado com o PostgreSQL) ou use o `psql` no `Command Prompt`:

```cmd
"C:\Program Files\PostgreSQL\<versão>\bin\psql.exe" -U postgres
```

No prompt do `psql`, execute:

```sql
CREATE DATABASE ticket_management;
CREATE USER ticket_user WITH PASSWORD 'ticket_password';
GRANT ALL PRIVILEGES ON DATABASE ticket_management TO ticket_user;
\q
```

### 4. Configuração do Backend

#### Criar Ambiente Virtual

```cmd
python -m venv venv
venc\Scripts\activate
```

#### Instalar Dependências

```cmd
pip install -r requirements.txt
```

#### Configurar Variáveis de Ambiente

Crie um ficheiro `.env` na raiz do projeto (`ticket-management-system/.env`) com o seguinte conteúdo:

```env
DATABASE_URL=postgresql://ticket_user:ticket_password@localhost/ticket_management
SECRET_KEY=your-secret-key-here
FLASK_ENV=development
```

#### Inicializar Base de Dados

```cmd
cd src
python main.py
```

O sistema criará automaticamente as tabelas e utilizadores demo na primeira execução.

### 5. Configuração do Frontend

#### Instalar Dependências

```cmd
cd frontend
npm install
# ou
pnpm install
```

#### Configurar Proxy

O ficheiro `vite.config.js` já está configurado para fazer proxy das chamadas API para o backend Flask.

### 6. Executar a Aplicação

#### Iniciar Backend (Abra um novo `Command Prompt` ou `PowerShell`)

```cmd
cd ticket-management-system\src
venc\Scripts\activate
python main.py
```

O backend estará disponível em `http://localhost:5000`

#### Iniciar Frontend (Abra outro novo `Command Prompt` ou `PowerShell`)

```cmd
cd ticket-management-system\frontend
npm run dev
# ou
pnpm run dev
```

O frontend estará disponível em `http://localhost:5173`

### 7. Acesso ao Sistema

O sistema cria automaticamente utilizadores demo para teste:

#### Administrador
- **Username**: admin
- **Password**: admin123

#### Equipa Analytics
- **Username**: analyst1
- **Password**: analyst123

#### Requester
- **Username**: requester1
- **Password**: requester123

## Resolução de Problemas (Troubleshooting)

### PostgreSQL não inicia

Verifique os serviços do Windows. Procure por "PostgreSQL" e inicie o serviço manualmente.

### Erro de Conexão à Base de Dados

Verifique se o PostgreSQL está a funcionar e se as credenciais no ficheiro `.env` estão corretas.

### Porta em Uso

Se receber um erro de "Address already in use" (porta já em uso), pode ser que outra aplicação esteja a usar as portas 5000 (backend) ou 5173 (frontend).

Para verificar qual processo está a usar a porta e matá-lo:

```cmd
netstat -ano | findstr :5000
taskkill /PID <PID> /F
```
(Substitua `<PID>` pelo número do processo que aparece no `netstat`)

### Dependências em Falta

- **Backend**: Certifique-se de que o ambiente virtual está ativado (`venv\Scripts\activate`) e execute `pip install -r requirements.txt`.
- **Frontend**: Navegue até a pasta `frontend` (`cd frontend`) e execute `npm install` ou `pnpm install`.

## Próximos Passos

1. Aceda ao sistema em http://localhost:5173
2. Faça login com uma das contas demo
3. Explore as funcionalidades
4. Configure utilizadores reais
5. Personalize conforme necessário

Para mais detalhes, consulte o README.md principal.



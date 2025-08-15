# Ticket Management System

Um sistema completo de criação e gestão de tickets baseado na web para uso interno da empresa. O sistema permite que diferentes departamentos solicitem relatórios à equipa de Analytics através de um sistema de tickets estruturado.

## Características Principais

### 🔐 Autenticação de Utilizadores
- Sistema de login seguro com username e password
- Três tipos de papéis de utilizador:
  - **Requester**: Gestores ou líderes de equipa de outros departamentos
  - **Analytics Team**: Responsáveis por processar os tickets
  - **Admin**: Administradores do sistema com acesso completo

### 🎫 Gestão de Tickets (Vista do Requester)
- Criação de novos tickets para solicitação de relatórios
- Formulário com campos:
  - Título do Relatório
  - Descrição Detalhada
  - Fontes de Dados Necessárias
  - Prazo (opcional)
  - Prioridade (Baixa, Média, Alta)
- Atribuição automática de número único ao ticket
- Visualização de todos os tickets submetidos com:
  - Estado (Aberto, Em Progresso, Resolvido, Fechado)
  - Data da Última Atualização
  - Membro da Equipa Analytics Atribuído

### 📊 Gestão de Tickets (Vista da Equipa Analytics)
- Lista de todos os tickets submetidos
- Filtros por estado, prioridade e data
- Capacidade de:
  - Abrir tickets
  - Atualizar progresso
  - Adicionar comentários
  - Alterar estado
  - Marcar ticket como concluído

### 🔔 Atualizações de Estado e Notificações
- Notificações automáticas quando a equipa Analytics atualiza um ticket
- Fluxo de estados: Aberto → Em Progresso → Resolvido → Fechado

### ⭐ Inquérito de Satisfação
- Quando um ticket é marcado como Resolvido, o Requester deve completar um inquérito de satisfação
- Avaliação de 1 a 5 estrelas + comentário opcional
- Ticket só é fechado após conclusão do inquérito

### 👨‍💼 Funcionalidades de Administração
- Papel de Admin com capacidade de gerir utilizadores
- Dashboard com métricas globais:
  - Número de tickets por estado
  - Tempo médio de resolução
  - Classificações de satisfação

### 📱 Design Responsivo
- Interface limpa e profissional
- Compatível com desktop e dispositivos móveis
- Design moderno usando Tailwind CSS e componentes shadcn/ui

## Tecnologias Utilizadas

### Backend
- **Python Flask**: Framework web para API REST
- **PostgreSQL**: Base de dados relacional
- **SQLAlchemy**: ORM para gestão da base de dados
- **Flask-Login**: Gestão de sessões de utilizador
- **Flask-Bcrypt**: Encriptação de passwords
- **Flask-CORS**: Suporte para Cross-Origin Resource Sharing
- **Flask-Migrate**: Migrações de base de dados

### Frontend
- **React**: Biblioteca JavaScript para interface de utilizador
- **Vite**: Ferramenta de build e desenvolvimento
- **Tailwind CSS**: Framework CSS para estilização
- **shadcn/ui**: Componentes UI modernos
- **Lucide React**: Ícones
- **Axios**: Cliente HTTP para comunicação com API

### Base de Dados
- **PostgreSQL**: Sistema de gestão de base de dados relacional
- Esquema otimizado para gestão de tickets, utilizadores e notificações

## Estrutura do Projeto

```
ticket-management-system/
├── src/                          # Backend Flask
│   ├── main.py                   # Aplicação principal
│   ├── models/                   # Modelos de dados
│   │   ├── user.py              # Modelo de utilizador
│   │   ├── ticket.py            # Modelo de ticket
│   │   ├── notification.py      # Modelo de notificação
│   │   └── satisfaction.py      # Modelo de inquérito
│   └── routes/                   # Rotas da API
│       ├── auth.py              # Autenticação
│       ├── tickets.py           # Gestão de tickets
│       ├── notifications.py     # Notificações
│       ├── satisfaction.py      # Inquéritos de satisfação
│       ├── dashboard.py         # Dashboard e métricas
│       └── admin.py             # Administração
├── frontend/                     # Frontend React
│   ├── src/
│   │   ├── components/          # Componentes React
│   │   ├── contexts/            # Contextos (AuthContext)
│   │   ├── hooks/               # Hooks personalizados
│   │   └── App.jsx              # Componente principal
│   ├── public/                  # Ficheiros estáticos
│   └── package.json             # Dependências do frontend
├── requirements.txt              # Dependências do backend
└── README.md                    # Esta documentação
```



## Instalação e Configuração

### Pré-requisitos

- Python 3.11 ou superior
- Node.js 18 ou superior
- PostgreSQL 12 ou superior
- Git

### 1. Clonar o Repositório

```bash
git clone <repository-url>
cd ticket-management-system
```

### 2. Configuração da Base de Dados

#### Instalar PostgreSQL (Ubuntu/Debian)
```bash
sudo apt update
sudo apt install postgresql postgresql-contrib
sudo systemctl start postgresql
sudo systemctl enable postgresql
```

#### Criar Base de Dados e Utilizador
```bash
sudo -u postgres psql -c "CREATE DATABASE ticket_management;"
sudo -u postgres psql -c "CREATE USER ticket_user WITH PASSWORD 'ticket_password';"
sudo -u postgres psql -c "GRANT ALL PRIVILEGES ON DATABASE ticket_management TO ticket_user;"
```

### 3. Configuração do Backend

#### Criar Ambiente Virtual
```bash
python3 -m venv venv
source venv/bin/activate  # Linux/Mac
# ou
venv\Scripts\activate     # Windows
```

#### Instalar Dependências
```bash
pip install -r requirements.txt
```

#### Configurar Variáveis de Ambiente
Crie um ficheiro `.env` na raiz do projeto:
```env
DATABASE_URL=postgresql://ticket_user:ticket_password@localhost/ticket_management
SECRET_KEY=your-secret-key-here
FLASK_ENV=development
```

#### Inicializar Base de Dados
```bash
cd src
python main.py
```

O sistema criará automaticamente as tabelas e utilizadores demo na primeira execução.

### 4. Configuração do Frontend

#### Instalar Dependências
```bash
cd frontend
npm install
# ou
pnpm install
```

#### Configurar Proxy (já configurado)
O ficheiro `vite.config.js` já está configurado para fazer proxy das chamadas API para o backend Flask.

### 5. Executar a Aplicação

#### Iniciar Backend
```bash
cd src
source ../venv/bin/activate
python main.py
```
O backend estará disponível em `http://localhost:5000`

#### Iniciar Frontend (novo terminal)
```bash
cd frontend
npm run dev
# ou
pnpm run dev
```
O frontend estará disponível em `http://localhost:5173`

### 6. Acesso ao Sistema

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

## Configuração para Produção

### Backend (Flask)

1. **Configurar Servidor WSGI**
```bash
pip install gunicorn
gunicorn -w 4 -b 0.0.0.0:5000 main:app
```

2. **Configurar Nginx (opcional)**
```nginx
server {
    listen 80;
    server_name your-domain.com;

    location / {
        proxy_pass http://127.0.0.1:3000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
    }

    location /api {
        proxy_pass http://127.0.0.1:5000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
    }
}
```

### Frontend (React)

1. **Build para Produção**
```bash
cd frontend
npm run build
```

2. **Servir Ficheiros Estáticos**
Os ficheiros de produção estarão na pasta `frontend/dist/` e podem ser servidos por qualquer servidor web (Nginx, Apache, etc.).

### Base de Dados

Para produção, recomenda-se:
- Configurar backup automático da base de dados
- Usar SSL para conexões
- Configurar monitoring e logs
- Otimizar configurações do PostgreSQL

## Variáveis de Ambiente

### Backend (.env)
```env
DATABASE_URL=postgresql://user:password@host:port/database
SECRET_KEY=your-secret-key-here
FLASK_ENV=production
CORS_ORIGINS=http://localhost:3000,https://your-domain.com
```

### Frontend
As configurações do frontend são definidas no `vite.config.js` e podem ser ajustadas conforme necessário.


## Guia de Uso

### Para Requesters

1. **Login**: Aceda ao sistema com as suas credenciais
2. **Dashboard**: Veja um resumo dos seus tickets
3. **Criar Ticket**: 
   - Clique em "Create Ticket"
   - Preencha todos os campos obrigatórios
   - Seja específico na descrição
   - Selecione a prioridade adequada
4. **Acompanhar Tickets**: 
   - Veja o estado dos seus tickets em "My Tickets"
   - Receba notificações sobre atualizações
5. **Inquérito de Satisfação**: 
   - Complete o inquérito quando o ticket for resolvido
   - A sua avaliação ajuda a melhorar o serviço

### Para Equipa Analytics

1. **Login**: Aceda com credenciais de analytics
2. **Dashboard**: Veja métricas dos tickets atribuídos
3. **Gerir Tickets**:
   - Veja todos os tickets em "All Tickets"
   - Use filtros para encontrar tickets específicos
   - Atualize o estado conforme o progresso
   - Adicione comentários para comunicar com requesters
4. **Atribuição**: Tickets podem ser atribuídos a membros específicos

### Para Administradores

1. **Dashboard Completo**: Veja métricas globais do sistema
2. **Gestão de Utilizadores**: Adicione, edite ou remova utilizadores
3. **Relatórios**: Aceda a estatísticas detalhadas
4. **Configurações**: Gerir configurações do sistema

## API Endpoints

### Autenticação
```
POST /api/auth/login
POST /api/auth/logout
GET  /api/auth/check-session
```

### Tickets
```
GET    /api/tickets              # Listar tickets
POST   /api/tickets              # Criar ticket
GET    /api/tickets/{id}         # Obter ticket específico
PUT    /api/tickets/{id}         # Atualizar ticket
DELETE /api/tickets/{id}         # Eliminar ticket
```

### Utilizadores
```
GET    /api/users               # Listar utilizadores (admin)
POST   /api/users               # Criar utilizador (admin)
PUT    /api/users/{id}          # Atualizar utilizador
```

### Dashboard
```
GET    /api/dashboard/stats     # Estatísticas do dashboard
GET    /api/dashboard/my-stats  # Estatísticas pessoais
```

### Notificações
```
GET    /api/notifications       # Listar notificações
PUT    /api/notifications/{id}  # Marcar como lida
```

### Satisfação
```
POST   /api/satisfaction        # Submeter inquérito
GET    /api/satisfaction/stats  # Estatísticas de satisfação
```

## Esquema da Base de Dados

### Tabela: users
```sql
CREATE TABLE users (
    id SERIAL PRIMARY KEY,
    username VARCHAR(80) UNIQUE NOT NULL,
    email VARCHAR(120) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    full_name VARCHAR(100) NOT NULL,
    role VARCHAR(20) NOT NULL CHECK (role IN ('requester', 'analytics', 'admin')),
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```

### Tabela: tickets
```sql
CREATE TABLE tickets (
    id SERIAL PRIMARY KEY,
    ticket_number VARCHAR(20) UNIQUE NOT NULL,
    title VARCHAR(200) NOT NULL,
    description TEXT NOT NULL,
    data_sources TEXT,
    deadline DATE,
    priority VARCHAR(10) NOT NULL CHECK (priority IN ('low', 'medium', 'high')),
    status VARCHAR(20) NOT NULL CHECK (status IN ('open', 'in_progress', 'resolved', 'closed')),
    requester_id INTEGER REFERENCES users(id),
    assigned_to_id INTEGER REFERENCES users(id),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    resolved_at TIMESTAMP,
    closed_at TIMESTAMP
);
```

### Tabela: notifications
```sql
CREATE TABLE notifications (
    id SERIAL PRIMARY KEY,
    user_id INTEGER REFERENCES users(id),
    ticket_id INTEGER REFERENCES tickets(id),
    message TEXT NOT NULL,
    is_read BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```

### Tabela: satisfaction_surveys
```sql
CREATE TABLE satisfaction_surveys (
    id SERIAL PRIMARY KEY,
    ticket_id INTEGER REFERENCES tickets(id),
    rating INTEGER NOT NULL CHECK (rating >= 1 AND rating <= 5),
    comment TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```

## Troubleshooting

### Problemas Comuns

#### 1. Erro de Conexão à Base de Dados
```
Error: could not connect to server
```
**Solução**: Verifique se o PostgreSQL está a funcionar e as credenciais estão corretas.

#### 2. Erro de CORS no Frontend
```
Access to fetch at 'http://localhost:5000' from origin 'http://localhost:5173' has been blocked by CORS policy
```
**Solução**: Verifique se o Flask-CORS está configurado corretamente no backend.

#### 3. Módulos Python em Falta
```
ModuleNotFoundError: No module named 'flask'
```
**Solução**: Ative o ambiente virtual e instale as dependências:
```bash
source venv/bin/activate
pip install -r requirements.txt
```

#### 4. Porta em Uso
```
Error: Port 5000 is already in use
```
**Solução**: Mate o processo que está a usar a porta ou use uma porta diferente:
```bash
lsof -ti:5000 | xargs kill -9
```

#### 5. Problemas de Permissões PostgreSQL
```
FATAL: role "ticket_user" does not exist
```
**Solução**: Recrie o utilizador da base de dados:
```bash
sudo -u postgres createuser -P ticket_user
sudo -u postgres createdb -O ticket_user ticket_management
```

### Logs e Debugging

#### Backend Logs
Os logs do Flask são exibidos no terminal onde o servidor está a funcionar. Para logs mais detalhados:
```python
import logging
logging.basicConfig(level=logging.DEBUG)
```

#### Frontend Debugging
Use as ferramentas de desenvolvimento do browser (F12) para ver erros JavaScript e chamadas de rede.

#### Base de Dados
Para verificar o estado da base de dados:
```bash
sudo -u postgres psql ticket_management
\dt  # Listar tabelas
\d users  # Descrever tabela users
```

## Manutenção

### Backup da Base de Dados
```bash
pg_dump -U ticket_user -h localhost ticket_management > backup.sql
```

### Restaurar Backup
```bash
psql -U ticket_user -h localhost ticket_management < backup.sql
```

### Atualizar Dependências
```bash
# Backend
pip list --outdated
pip install --upgrade package_name

# Frontend
npm outdated
npm update
```

### Monitorização
Recomenda-se implementar:
- Logs centralizados (ELK Stack)
- Monitorização de performance (New Relic, DataDog)
- Alertas para erros críticos
- Backup automático da base de dados

## Contribuição

Para contribuir para o projeto:

1. Faça fork do repositório
2. Crie uma branch para a sua feature (`git checkout -b feature/nova-funcionalidade`)
3. Commit as suas alterações (`git commit -am 'Adicionar nova funcionalidade'`)
4. Push para a branch (`git push origin feature/nova-funcionalidade`)
5. Crie um Pull Request

## Licença

Este projeto está licenciado sob a Licença MIT - veja o ficheiro LICENSE para detalhes.

## Suporte

Para suporte técnico ou questões sobre o sistema:
- Crie uma issue no repositório
- Contacte a equipa de desenvolvimento
- Consulte a documentação da API

---

**Desenvolvido para gestão eficiente de solicitações de relatórios entre departamentos.**


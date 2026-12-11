# 🎮 Gamedex

# ▶️ Explicação do projeto em vídeo: https://www.youtube.com/watch?v=PUy3J7ebXEQ

Aplicativo mobile desenvolvido em **Flutter** para consulta, pesquisa e organização de jogos eletrônicos. O Gamedex permite explorar jogos populares, pesquisar títulos, visualizar informações e manter uma coleção pessoal de favoritos sincronizada com a conta do usuário.

## 📱 Sobre o projeto

O Gamedex foi desenvolvido com o objetivo de oferecer uma experiência simples e organizada para quem deseja descobrir e acompanhar jogos eletrônicos.

A aplicação utiliza a API IGDB para obter informações sobre os jogos, Firebase para autenticação e sincronização de dados, além de SQLite para armazenamento local dos favoritos.

## ✨ Funcionalidades

- **Autenticação de usuários:** login integrado ao Firebase Authentication, incluindo autenticação com Google, e opção de criar nova conta, que também sincroniza no Firebase.
- **Jogos populares:** exibição de jogos populares consultados por meio da IGDB.
- **Pesquisa de jogos:** busca de títulos no catálogo da API.
- **Detalhes dos jogos:** visualização das informações disponíveis sobre cada jogo.
- **Sistema de favoritos:** possibilidade de adicionar e remover jogos da coleção pessoal.
- **Sincronização em nuvem:** armazenamento dos favoritos no Cloud Firestore, vinculados à conta do usuário.
- **Armazenamento local:** utilização do SQLite para manter os dados no dispositivo.
- **Perfil do usuário:** exibição das informações da conta e opção de sair.
- **Navegação inferior:** acesso às principais áreas do aplicativo por meio de uma barra de navegação.

## 🛠️ Tecnologias utilizadas

| Tecnologia | Finalidade |
|---|---|
| Flutter | Desenvolvimento da aplicação mobile |
| Dart | Linguagem de programação |
| IGDB API | Consulta de informações sobre jogos |
| Cloudflare Workers | Backend intermediário para comunicação com a IGDB |
| Firebase Authentication | Autenticação dos usuários |
| Cloud Firestore | Armazenamento e sincronização dos favoritos |
| SQLite | Persistência local dos dados |
| Git e GitHub | Controle de versão e hospedagem do código |

## 🏗️ Arquitetura do projeto

O projeto está organizado de forma a separar as responsabilidades da aplicação.

```text
gamedex/
│
├── android/                 # Configurações da plataforma Android
├── ios/                     # Configurações da plataforma iOS
├── images/                  # Imagens e recursos visuais
│
├── lib/
│   ├── database/            # Gerenciamento do banco SQLite
│   ├── models/              # Modelos de dados
│   ├── repositories/        # Acesso e organização dos dados
│   ├── screens/             # Telas da aplicação
│   ├── services/            # Serviços e integrações
│   ├── main.dart            # Ponto de entrada
│   └── firebase_options.dart
│
├── functions/               # Firebase Cloud Functions
│
├── igdb-backend/            # Backend Cloudflare Workers
│   ├── src/
│   └── wrangler.jsonc
│
├── test/                    # Testes automatizados
│
├── pubspec.yaml             # Dependências do Flutter
└── README.md                # Documentação do projeto
```

## 🔌 Integração com a IGDB API

A aplicação utiliza a **IGDB API (Internet Games Database)** para consultar informações sobre jogos eletrônicos.

A comunicação é realizada por meio de um backend intermediário desenvolvido com Cloudflare Workers.

Esse backend recebe as solicitações do aplicativo, realiza as requisições necessárias à IGDB e retorna os dados para o Flutter.

Essa arquitetura permite manter as credenciais de acesso à API no ambiente do servidor, evitando sua exposição diretamente no aplicativo.

## ☁️ Firebase e sincronização de favoritos

O Firebase é utilizado para gerenciar a autenticação e a persistência dos favoritos na nuvem.

O funcionamento ocorre da seguinte maneira:

1. O usuário realiza o login no aplicativo.
2. O Firebase Authentication identifica a conta.
3. Os favoritos são armazenados localmente utilizando SQLite.
4. Os dados são sincronizados com o Cloud Firestore.
5. Ao acessar novamente a mesma conta, o aplicativo recupera os favoritos associados ao usuário.

Dessa forma, os favoritos podem ser recuperados mesmo após a reinstalação do aplicativo, desde que estejam sincronizados com a nuvem.

## ⚙️ Como executar o projeto

### Pré-requisitos

- Flutter SDK instalado.
- Dart SDK compatível com a versão do Flutter.
- Android Studio ou Visual Studio Code.
- Emulador Android ou dispositivo físico.
- Projeto Firebase configurado.
- Backend IGDB configurado no Cloudflare Workers.

### 1. Clonar o repositório

```bash
git clone https://github.com/SEU-USUARIO/SEU-REPOSITORIO.git
```

### 2. Acessar a pasta

```bash
cd gamedex
```

### 3. Instalar as dependências

```bash
flutter pub get
```

### 4. Configurar o Firebase

Configure um projeto no Firebase e gere os arquivos de configuração necessários para as plataformas utilizadas.

Verifique também a configuração do Firebase Authentication e do Cloud Firestore.

### 5. Configurar o backend IGDB

Entre na pasta do backend:

```bash
cd igdb-backend
```

Instale as dependências:

```bash
npm install
```

Configure as credenciais necessárias da IGDB como variáveis ou secrets do ambiente Cloudflare Workers e publique o backend conforme a configuração do projeto.

### 6. Executar o aplicativo

Na raiz do projeto:

```bash
flutter run
```

## 🧠 Gerenciamento de estado

O aplicativo utiliza os recursos nativos do Flutter para gerenciamento de estado, principalmente:

- `StatefulWidget`
- `setState()`
- `IndexedStack`
- `BottomNavigationBar`

Essa abordagem permite atualizar a interface conforme as interações do usuário e preservar o estado das telas durante a navegação.

## 🔒 Segurança

- As credenciais privadas da IGDB devem permanecer no ambiente do backend.
- O acesso aos dados dos usuários deve ser protegido pelas regras de segurança do Firebase.
- Os favoritos são associados ao identificador individual de cada usuário.
- Arquivos com credenciais e informações sensíveis não devem ser publicados no repositório.

## 👨‍💻 Autor

**Leonard Vale**

Desenvolvedor do projeto Gamedex.

## 📄 Licença

Projeto desenvolvido para fins acadêmicos e de aprendizado em desenvolvimento mobile com Flutter.

---

**Gamedex — Explore jogos, descubra novidades e organize seus favoritos! 🎮**


<img width="800" height="1280" alt="4900124155492109980" src="https://github.com/user-attachments/assets/df5c6b10-fb63-4429-905e-da054db82d62" />
<img width="800" height="1280" alt="4900124155492109981" src="https://github.com/user-attachments/assets/e18a5f94-45ce-4257-825b-2a6363093c70" />
<img width="800" height="1280" alt="4900124155492109982" src="https://github.com/user-attachments/assets/4d0e0f60-c7d7-4085-8204-320232f200f2" />
<img width="800" height="1280" alt="4900124155492109983" src="https://github.com/user-attachments/assets/9ca8d376-bf1e-4553-b59f-21072e068758" />
<img width="800" height="1280" alt="4900124155492109984" src="https://github.com/user-attachments/assets/01c80f46-a253-40c3-b3f7-3728105c0b9b" />
<img width="800" height="1280" alt="4900124155492109985" src="https://github.com/user-attachments/assets/12af89cd-eebd-461e-8499-6b60a8447768" />
<img width="800" height="1280" alt="4900124155492109986" src="https://github.com/user-attachments/assets/26d7b94b-8602-4e36-b750-0a0164f1577d" />
<img width="800" height="1280" alt="4900124155492109987" src="https://github.com/user-attachments/assets/ca36a2a6-a559-4a22-b6cb-63f4f527264d" />
<img width="800" height="1280" alt="4900124155492109988" src="https://github.com/user-attachments/assets/8666747c-a8fc-423f-9156-c9a1c7938991" />

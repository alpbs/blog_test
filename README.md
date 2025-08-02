# 📦 Rails Importer - JSONPlaceholder Integration

Este projeto é uma aplicação Ruby on Rails que importa dados de usuários da [JSONPlaceholder](https://jsonplaceholder.typicode.com/) e realiza um processamento assíncrono com Sidekiq para importar posts, comentários e aplicar lógica de aprovação de comentários com base em uma *white list* de palavras.

## 🔄 Fluxo de Importação

1. **Importação de Usuário**
   - A importação começa com o envio do `username` via endpoint.
   - O usuário correspondente é buscado e salvo no banco local.

2. **Importação de Posts**
   - Após o usuário ser importado, um job do Sidekiq é executado para buscar e salvar os posts do usuário.

3. **Importação de Comentários**
   - Para cada post importado, um novo job é agendado para importar os comentários relacionados.

4. **Aprovação de Comentários**
   - Após os comentários serem importados, outro job verifica cada comentário:
     - Se o comentário contiver **duas ou mais palavras** presentes na *white list*, ele será marcado como `aprovado`.
     - Caso contrário, será `rejeitado`.

---

## 🚀 Endpoints Principais

### 1. Importar um Usuário

Inicia o processo de importação (usuário → posts → comentários → aprovação):

```bash
curl --header "Content-Type: application/json" \
     --request POST \
     --data '{"username":"Bret"}' \
     http://localhost:3000/users
```

---

### 1.1 Ver o Progresso da Importação

Retorna o status atual da importação de um usuário (incluindo posts, comentários e aprovações):

```bash
curl --header "Content-Type: application/json" \
     http://localhost:3000/users/:id
```

Substitua `:id` pelo ID do usuário.

---

### 2. Adicionar uma Palavra à White List

Adiciona uma nova palavra à lista branca de aprovação:

```bash
curl --header "Content-Type: application/json" \
     --request POST \
     --data '{"word":"est"}' \
     http://localhost:3000/white_lists
```

---

### 3. Remover uma Palavra da White List

Remove uma palavra específica da lista branca:

```bash
curl --header "Content-Type: application/json" \
     --request DELETE \
     http://localhost:3000/white_lists/:id
```

Substitua `:id` pelo ID da palavra a ser removida.

---

## 🔧 Setup do Projeto

1. Clone o repositório:
   ```bash
   git clone https://github.com/seu-usuario/seu-projeto.git
   cd seu-projeto
   ```

2. Instale as dependências:
   ```bash
   bundle install
   ```

3. Configure o banco de dados:
   ```bash
   rails db:create db:migrate
   ```

4. Inicie o Sidekiq:
   ```bash
   bundle exec sidekiq
   ```

5. Inicie o servidor Rails:
   ```bash
   rails server
   ```

---

## 🧪 Testes

Se houver testes, adicione instruções aqui. Exemplo:

```bash
bundle exec rspec
```

---

## 📌 Notas

- Certifique-se de que o Redis esteja rodando para que o Sidekiq funcione corretamente.
- É necessário definir a variável de ambiente `DEEPL_AUTH_KEY` com sua chave de autenticação do DeepL:
  ```bash
  export DEEPL_AUTH_KEY='your_key'
  ```

- A lista branca pode ser usada para refinar os critérios de aprovação de comentários conforme necessário.

# Todo List — Elixir + Phoenix LiveView
**Alunas:** Ana Iara Loayza e Milena Neves

🎥 **Vídeo de apresentação:** (https://www.youtube.com/watch?v=UUOjtIZJvxo)

**Tutorial original:** [Como Criar um App Todo List com Elixir e LiveView do Zero](https://lambdageo-edu.github.io/lambdageo-tutorials/elixir/)

## Descrição

Aplicação de lista de tarefas (Todo List) construída de forma incremental para estudar o Phoenix LiveView.

- **Linguagem e framework:** Elixir, Phoenix 1.8 e Phoenix LiveView. O estado fica no servidor e a página é atualizada em tempo real por WebSocket.
- **Persistência:** Ecto com SQLite (schema, migrations e changesets).
- **Visual:** Tailwind CSS v4 com daisyUI, com suporte a tema claro e escuro.
- **Funcionalidades:** criar tarefas (com validação), listar, marcar como concluída e excluir.

## Pré-requisitos

| Ferramenta | Versão |
|---|---|
| Erlang/OTP | 26 ou superior |
| Elixir | 1.17 ou superior |

No Linux/WSL, instale também o `inotify-tools` para o recarregamento automático da página durante o desenvolvimento.

## Como Rodar

```bash
# 1. Clonar o repositório
git clone https://github.com/iaraloayza/elixir_todo_list.git
cd elixir_todo_list

# 2. Instalar as dependências e preparar os assets (Tailwind e esbuild)
mix setup

# 3. Criar o banco SQLite e aplicar as migrations
mix ecto.create
mix ecto.migrate

# 4. Iniciar o servidor
mix phx.server
```

Depois, abra [http://localhost:4000](http://localhost:4000) no navegador.

Para rodar os testes: `mix test`.

## Estrutura Principal

| Arquivo | O que faz |
|---|---|
| `lib/elixir_todo_list_web/live/todo_live.ex` | A LiveView: estado (`mount`), eventos (`handle_event`) e HTML (`render`) |
| `lib/elixir_todo_list/task.ex` | Schema `Task` e seu changeset (validações) |
| `lib/elixir_todo_list/repo.ex` | Conexão com o banco de dados (`Ecto.Repo`) |
| `priv/repo/migrations/` | Migrations que criam a tabela `tasks` |

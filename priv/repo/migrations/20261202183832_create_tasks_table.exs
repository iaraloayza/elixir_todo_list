defmodule ElixirTodoList.Repo.Migrations.CreateTasksTable do
  use Ecto.Migration

  def change do
    create table(:tasks) do
      add :title, :string
      add :completed, :boolean, default: false

      # Adiciona as colunas inserted_at e updated_at
      timestamps(type: :utc_datetime)
    end
  end
end

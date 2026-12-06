defmodule ElixirTodoListWeb.TodoLive do
  use ElixirTodoListWeb, :live_view

  # Atalhos (aliases) para não digitar o nome completo toda hora
  alias ElixirTodoList.Repo
  alias ElixirTodoList.Task

  # mount/3 é o "construtor" do LiveView — chamado quando a página é carregada
  @impl true
  def mount(_params, _session, socket) do
    tasks = Repo.all(Task)                     # Lê as tarefas do banco de dados
    changeset = Task.changeset(%Task{}, %{})   # Cria um "molde" vazio
    form = to_form(changeset)                  # Converte para o formulário de UI

    socket =
      assign(socket,
        tasks: tasks,
        form: form
      )

    {:ok, socket}
  end

  # Captura o evento de digitação no campo
  @impl true
  def handle_event("save_task", %{"task" => task_params}, socket) do
    # 1. Cria um changeset com os dados do formulário
    changeset = Task.changeset(%Task{}, task_params)

    # 2. Tenta inserir no banco — e trata os DOIS resultados possíveis
    socket_atualizado =
      case Repo.insert(changeset) do
        # 2A. SUCESSO!
        {:ok, _new_task} ->
          novo_changeset_vazio = Task.changeset(%Task{}, %{})

          socket
          |> assign(:tasks, Repo.all(Task))              # Recarrega as tarefas
          |> assign(:form, to_form(novo_changeset_vazio)) # Reseta o formulário
          |> put_flash(:info, "Tarefa salva com sucesso!")

        # 2B. FALHA! (validação — ex: título em branco)
        {:error, failed_changeset} ->
          # Re-atribui o formulário *com os erros* para exibi-los
          assign(socket, form: to_form(failed_changeset))
      end

    # 3. Retorna o socket atualizado
    {:noreply, socket_atualizado}
  end

  # Captura o clique no botão "×" de uma tarefa
  # O phx-value-id={task.id} envia o id da tarefa nos parâmetros do evento
  @impl true
  def handle_event("delete", %{"id" => id}, socket) do
    # 1. Busca a tarefa no banco (retorna nil se não existir)
    task = Repo.get(Task, id)

    # 2. Se encontrou, remove do banco
    if task, do: Repo.delete(task)

    # 3. Recarrega a lista e avisa o usuário
    socket =
      socket
      |> assign(:tasks, Repo.all(Task))
      |> put_flash(:info, "Tarefa removida com sucesso!")

    {:noreply, socket}
  end

  # Captura a mudança do checkbox de uma tarefa
  # O phx-value-id={task.id} envia o id; o formulário envia "task" => %{"completed" => ...}
  @impl true
  def handle_event("toggle_complete", %{"id" => id, "task" => task_params}, socket) do
    # 1. Busca a tarefa correspondente no banco
    task = Repo.get!(Task, id)

    # 2. Lê o novo estado do checkbox
    #    (graças ao campo oculto, "completed" é sempre "true" ou "false")
    completed_status = task_params["completed"] == "true"

    # 3. Cria um changeset de ATUALIZAÇÃO (repare: partimos de 'task',
    #    a struct vinda do banco — não de %Task{} vazio!)
    changeset = Task.changeset(task, %{completed: completed_status})

    # 4. Atualiza o registro no banco de dados
    Repo.update(changeset)

    # 5. Recarrega a lista para atualizar a UI
    socket = assign(socket, tasks: Repo.all(Task))
    {:noreply, socket}
  end

  # render/1 define o HTML que será exibido
  @impl true
  def render(assigns) do
    ~H"""
    <Layouts.app flash={@flash}>
      <div class="w-full max-w-lg mx-auto p-6 bg-base-100 border border-base-300 rounded-box shadow-md">
        <h1 class="text-3xl font-bold mb-6 text-center text-base-content">
          Minha Lista de Tarefas
        </h1>

        <%!-- O formulário agora usa @form --%>
        <.form for={@form} id="task-form" phx-submit="save_task">
          <.input
            field={@form[:title]}
            type="text"
            label="Nova Tarefa"
            placeholder="O que precisa ser feito?"
          />
          <.button variant="primary" class="btn btn-primary w-full" phx-disable-with="Salvando...">
            Adicionar Tarefa
          </.button>
        </.form>

        <%!-- A LISTA DE TAREFAS --%>
        <div class="mt-8">
          <p :if={@tasks == []} class="py-6 text-center text-base-content/60">
            Nenhuma tarefa ainda. Que tal adicionar a primeira?
          </p>

          <ul id="task-list" class="divide-y divide-base-300">
            <li
              :for={task <- @tasks}
              id={"task-#{task.id}"}
              class="flex justify-between items-center gap-3 py-3"
            >
              <% task_form = Task.changeset(task, %{}) |> to_form(id: "task-form-#{task.id}") %>

              <.form
                for={task_form}
                phx-change="toggle_complete"
                phx-value-id={task.id}
                class="flex-grow"
              >
                <%!-- [&_.fieldset]:mb-0 tira a margem que o <.input> coloca embaixo do checkbox --%>
                <div class="flex items-center gap-3 [&_.fieldset]:mb-0">
                  <.input
                    type="checkbox"
                    field={task_form[:completed]}
                    class="checkbox checkbox-primary checkbox-sm shrink-0"
                  />

                  <%!-- Um <label> separado para controle total do estilo --%>
                  <label class={
                    if task.completed,
                      do: "line-through text-base-content/50 italic",
                      else: "text-base-content font-medium"
                  }>
                    {task.title}
                  </label>
                </div>
              </.form>

              <%!-- Botão HTML comum (e não <.button>) para poder usar type="button" --%>
              <button
                type="button"
                phx-click="delete"
                phx-value-id={task.id}
                class="btn btn-ghost btn-sm btn-circle text-error"
                aria-label="Excluir tarefa"
              >
                <.icon name="hero-trash" class="size-4" />
              </button>
            </li>
          </ul>
        </div>
      </div>
    </Layouts.app>
    """
  end
end

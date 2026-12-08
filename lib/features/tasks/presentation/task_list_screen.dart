import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'tasks_view_model.dart';
import 'task_form_screen.dart';
import 'task_search_controls.dart';

class TaskListScreen extends StatelessWidget {
  const TaskListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<TasksViewModel>();

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: viewModel.isSaving || viewModel.isLoading
            ? null
            : () async {
                final draft = await context.push<TaskDraft>('/new');

                if (!context.mounted || draft == null) return;

                final vm = context.read<TasksViewModel>();

                if (vm.isSaving || vm.isLoading) return;

                try {
                  await vm.createTask(
                    draft.title,
                    draft.description,
                    draft.priority,
                  );

                  if (!context.mounted) return;

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Tarea creada correctamente.'),
                    ),
                  );
                } catch (error) {
                  if (!context.mounted) return;

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('No se pudo crear la tarea.')),
                  );
                }
              },
        icon: viewModel.isSaving
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.add),
        label: Text(viewModel.isSaving ? 'Guardando...' : 'Nueva tarea'),
      ),

      appBar: AppBar(
        title: const Text('Mis tareas'),
        actions: [
          IconButton(
            tooltip: 'Actualizar tareas',
            onPressed: viewModel.isSaving || viewModel.isLoading
                ? null
                : () => context.read<TasksViewModel>().loadTasks(),
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            tooltip: 'Configuración',
            onPressed: () => context.push('/settings'),
            icon: const Icon(Icons.settings),
          ),
        ],
      ),
      body: _buildBody(context, viewModel),
    );
  }

  Widget _buildBody(BuildContext context, TasksViewModel viewModel) {
    if (viewModel.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (viewModel.errorMessage != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(viewModel.errorMessage!),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: viewModel.isSaving
                  ? null
                  : () => context.read<TasksViewModel>().loadTasks(),
              child: const Text('Reintentar'),
            ),
          ],
        ),
      );
    }

    if (viewModel.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Todavía no hay tareas para mostrar.'),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: viewModel.isSaving
                  ? null
                  : () => context.read<TasksViewModel>().loadTasks(),
              child: const Text('Actualizar'),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        const TaskSearchControls(),
        if (viewModel.visibleTasks.isEmpty)
          const Expanded(
            child: Center(child: Text('No hay resultados para estos filtros.')),
          )
        else
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                final vm = context.read<TasksViewModel>();
                if (vm.isSaving) return;
                await vm.loadTasks();
              },
              child: ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                itemCount: viewModel.visibleTasks.length,
                itemBuilder: (context, index) {
                  final task = viewModel.visibleTasks[index];

                  return Card(
                    child: ListTile(
                      leading: Icon(
                        task.isCompleted
                            ? Icons.check_circle
                            : Icons.radio_button_unchecked,
                        semanticLabel: task.isCompleted
                            ? 'Tarea completada'
                            : 'Tarea pendiente',
                      ),
                      title: Text(task.title),
                      subtitle: Text('Prioridad: ${task.priority}'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: viewModel.isSaving
                          ? null
                          : () => context.push('/task/${task.id}'),
                    ),
                  );
                },
              ),
            ),
          ),
      ],
    );
  }
}

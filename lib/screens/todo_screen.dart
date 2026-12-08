import 'package:flutter/material.dart';

import '../models.dart';
import '../repository.dart';
import '../validators.dart';
import '../widgets.dart';
import 'profile_screen.dart';

class TodoScreen extends StatefulWidget {
  const TodoScreen({super.key, required this.repo});
  final Repo repo;

  @override
  State<TodoScreen> createState() => _TodoScreenState();
}

class _TodoScreenState extends State<TodoScreen> {
  String _query = '';
  bool _grouped = false;

  Future<void> _showItemDialog({TodoItem? item}) async {
    final result = await showDialog<_ItemResult>(
      context: context,
      builder: (_) => _ItemDialog(item: item),
    );
    if (result == null) return;
    if (item == null) {
      await widget.repo.addTodo(result.name, result.status);
    } else {
      await widget.repo.updateTodo(item.id, name: result.name, status: result.status);
    }
  }

  Widget _tile(TodoItem t) {
    return Semantics(identifier: 'todo_item_${t.id}', child: Card(
      key: ValueKey('todo_item_${t.id}'),
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 4, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(identifier: 'todo_name_${t.id}', child: Text(t.name, key: ValueKey('todo_name_${t.id}'))),
            const SizedBox(height: 8),
            Row(
              children: [
                MergeSemantics(child: Semantics(identifier: 'todo_status_${t.id}', child: PopupMenuButton<TodoStatus>(
                  key: ValueKey('todo_status_${t.id}'),
                  tooltip: 'Change status',
                  onSelected: (s) => widget.repo.updateTodo(t.id, status: s),
                  itemBuilder: (_) => [
                    for (final s in TodoStatus.values)
                      PopupMenuItem(
                        key: ValueKey('status_option_${s.label}'),
                        value: s,
                        child: Semantics(identifier: 'status_option_${s.label}', child: Text(s.label)),
                      ),
                  ],
                  child: Chip(label: Text(t.status.label)),
                ))),
                const Spacer(),
                MergeSemantics(child: Semantics(identifier: 'edit_item_${t.id}', child: IconButton(
                  key: ValueKey('edit_item_${t.id}'),
                  tooltip: 'Edit',
                  icon: const Icon(Icons.edit),
                  onPressed: () => _showItemDialog(item: t),
                ))),
                MergeSemantics(child: Semantics(identifier: 'delete_item_${t.id}', child: IconButton(
                  key: ValueKey('delete_item_${t.id}'),
                  tooltip: 'Delete',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => widget.repo.deleteTodo(t.id),
                ))),
              ],
            ),
          ],
        ),
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.repo.currentUser!;
    final q = _query.trim().toLowerCase();
    final items = user.todos.where((t) => t.name.toLowerCase().contains(q)).toList();

    final List<Widget> children = [];
    if (items.isEmpty) {
      children.add(Padding(
        padding: const EdgeInsets.all(32),
        child: Center(child: Semantics(identifier: 'empty_list_text', child: Text('No items found', key: ValueKey('empty_list_text')))),
      ));
    } else if (_grouped) {
      for (final s in TodoStatus.values) {
        final group = items.where((t) => t.status == s).toList();
        if (group.isEmpty) continue;
        children.add(Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
          child: Semantics(identifier: 'group_header_${s.label}', child: Text('${s.label} (${group.length})',
              key: ValueKey('group_header_${s.label}'),
              style: Theme.of(context).textTheme.titleMedium)),
        ));
        children.addAll(group.map(_tile));
      }
    } else {
      children.addAll(items.map(_tile));
    }

    return Scaffold(
      appBar: AppBar(
        title: Semantics(identifier: 'todo_title', child: Text(user.fullName.isNotEmpty ? user.fullName : user.username,
            key: const ValueKey('todo_title'))),
        actions: [
          MergeSemantics(child: Semantics(identifier: 'profile_button', child: IconButton(
            key: const ValueKey('profile_button'),
            tooltip: 'Profile',
            icon: const Icon(Icons.person),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => ProfileScreen(repo: widget.repo)),
            ),
          ))),
        ],
      ),
      floatingActionButton: MergeSemantics(child: Semantics(identifier: 'add_item_button', child: FloatingActionButton(
        key: const ValueKey('add_item_button'),
        tooltip: 'Add item',
        onPressed: () => _showItemDialog(),
        child: const Icon(Icons.add),
      ))),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Semantics(identifier: 'search_field', child: TextField(
              key: const ValueKey('search_field'),
              decoration: const InputDecoration(
                hintText: 'Search',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (v) => setState(() => _query = v),
            )),
          ),
          Semantics(identifier: 'grouping_toggle', child: SegmentedButton<bool>(
            key: const ValueKey('grouping_toggle'),
            segments: [
              ButtonSegment(value: false, label: Semantics(identifier: 'group_none', child: Text('No grouping', key: ValueKey('group_none')))),
              ButtonSegment(value: true, label: Semantics(identifier: 'group_by_status', child: Text('By status', key: ValueKey('group_by_status')))),
            ],
            selected: {_grouped},
            onSelectionChanged: (s) => setState(() => _grouped = s.first),
          )),
          const SizedBox(height: 8),
          Expanded(
            child: Semantics(identifier: 'todo_list', child: ListView(
              key: const ValueKey('todo_list'),
              padding: const EdgeInsets.only(bottom: 88),
              children: children,
            )),
          ),
        ],
      ),
    );
  }
}

class _ItemResult {
  _ItemResult(this.name, this.status);
  final String name;
  final TodoStatus status;
}

class _ItemDialog extends StatefulWidget {
  const _ItemDialog({this.item});
  final TodoItem? item;

  @override
  State<_ItemDialog> createState() => _ItemDialogState();
}

class _ItemDialogState extends State<_ItemDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name = TextEditingController(text: widget.item?.name ?? '');
  late TodoStatus _status = widget.item?.status ?? TodoStatus.newItem;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.item == null ? 'Add item' : 'Edit item'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppTextField(
                id: 'item_name_field',
                controller: _name,
                label: 'Item Name',
                outlined: false,
                maxLines: null,
                check: validateItemName,
              ),
              const SizedBox(height: 16),
              Semantics(identifier: 'item_status_dropdown', child: DropdownButtonFormField<TodoStatus>(
                key: const ValueKey('item_status_dropdown'),
                value: _status,
                decoration: const InputDecoration(labelText: 'Status'),
                items: [
                  for (final s in TodoStatus.values)
                    DropdownMenuItem(
                      key: ValueKey('item_status_option_${s.label}'),
                      value: s,
                      child: Semantics(identifier: 'item_status_option_${s.label}', child: Text(s.label)),
                    ),
                ],
                onChanged: (s) => setState(() => _status = s!),
              )),
            ],
          ),
        ),
      ),
      actions: [
        MergeSemantics(child: Semantics(identifier: 'item_cancel_button', child: TextButton(
          key: const ValueKey('item_cancel_button'),
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ))),
        MergeSemantics(child: Semantics(identifier: 'item_save_button', child: FilledButton(
          key: const ValueKey('item_save_button'),
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              Navigator.of(context).pop(_ItemResult(_name.text.trim(), _status));
            }
          },
          child: const Text('Save'),
        ))),
      ],
    );
  }
}

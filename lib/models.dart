enum TodoStatus {
  newItem('New'),
  inProgress('In Progress'),
  done('Done');

  const TodoStatus(this.label);
  final String label;

  static TodoStatus fromLabel(String s) =>
      TodoStatus.values.firstWhere((e) => e.label == s, orElse: () => TodoStatus.newItem);
}

class TodoItem {
  TodoItem({required this.id, required this.name, this.status = TodoStatus.newItem});

  final int id;
  String name;
  TodoStatus status;

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'status': status.label};

  factory TodoItem.fromJson(Map<String, dynamic> j) => TodoItem(
        id: j['id'] as int,
        name: j['name'] as String,
        status: TodoStatus.fromLabel(j['status'] as String),
      );
}

class AppUser {
  AppUser({
    required this.username,
    required this.password,
    this.fullName = '',
    List<TodoItem>? todos,
  }) : todos = todos ?? [];

  final String username;
  String password;
  String fullName;
  final List<TodoItem> todos;

  Map<String, dynamic> toJson() => {
        'username': username,
        'password': password,
        'fullName': fullName,
        'todos': todos.map((t) => t.toJson()).toList(),
      };

  factory AppUser.fromJson(Map<String, dynamic> j) => AppUser(
        username: j['username'] as String,
        password: j['password'] as String,
        fullName: (j['fullName'] as String?) ?? '',
        todos: ((j['todos'] as List?) ?? [])
            .map((e) => TodoItem.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
      );
}

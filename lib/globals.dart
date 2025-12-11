library globals;

import 'package:loadbuster/main.dart';

String variation = 'A'; // 'A' or 'B'

var globalUsers = Map<String, User>();

void addUser(User user) {
  globalUsers[user.id] = (user);
}

User user0 = User(name: 'Adam');
User user1 = User(name: 'Frank');
User user2 = User(name: 'Ada');

var globalTags = Set<Tag>();

Task? taskToEdit;
bool? createTask = false;

DateTime? limitToEdit;

Task? taskForHistory;

String AppBarTitle = 'Details';
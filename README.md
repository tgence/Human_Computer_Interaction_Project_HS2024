
![Hello__Humans__Computers__and_Interactions_page-0001](https://github.com/user-attachments/assets/d3893250-e08f-4145-b95f-17908815c4b5)
![Hello__Humans__Computers__and_Interactions_page-0002](https://github.com/user-attachments/assets/9421ab21-c7ca-402f-8a28-bc8959d29fb7)
![Hello__Humans__Computers__and_Interactions_page-0003](https://github.com/user-attachments/assets/db901bb6-27a0-405b-95f9-fb71c013512c)




# loadbuster A/B Testing

Version A or B can be set with `String variation = 'A'; // 'A' or 'B'` in 
`globals.dart`.

## Installation

To install the app on android device:
```
flutter build apk --debug
flutter install
```

In order to run on a Computer, run the app with `Medium Phone API 35 mobile emulator`, which comes pre installed with android Studio.

## Pre populated with Data

The App comes with three users and some tasks already hard coded. This can be modified in `main.dart` in `void main() { //... }`

```Dart
void main() {
  

  // Populate with Example Data

  globals.addUser(globals.user0);
  globals.user0.color = Colors.blue;
  globals.addUser(globals.user1);
  globals.user1.color = Colors.green;
  globals.addUser(globals.user2);
  globals.user2.color = Colors.purple;

  
  for (User user in globals.globalUsers.values) {
    int t = 0; // for numbering tasks
    for (var i = -10; i < 10; i++) {
      // Set a random limit for each day.
      user.setMentalLoadLimit(DateTime.now().add(Duration(days: i)), 45+Random().nextInt(45).toDouble());
    }
  }

  for (var i = -10; i <= 10; i++) {
    globals.user0.addTask(Task(name: 'Dishes', dueDate: DateTime.now().add(Duration(days: i)), mentalLoad: (10+Random().nextInt(5)).toDouble()));
    globals.user2.addTask(Task(name: 'Feed Cat', dueDate: DateTime.now().add(Duration(days: i)), mentalLoad: (15+Random().nextInt(5)).toDouble()));

  }

  for (var i = -10; i <= 10; i += 2) {
    globals.user0.addTask(Task(name: 'Emtpy bin', dueDate: DateTime.now().add(Duration(days: i)), mentalLoad: (5+Random().nextInt(10)).toDouble()));
  }

  for (var i = -10; i <= 10; i += 3) {
    globals.user0.addTask(Task(name: 'Call Mother', dueDate: DateTime.now().add(Duration(days: i)), mentalLoad: (25+Random().nextInt(10)).toDouble()));
    globals.user1.addTask(Task(name: 'Vacuum', dueDate: DateTime.now().add(Duration(days: i)), mentalLoad: (15+Random().nextInt(10)).toDouble()));
  }

  globals.user0.addTask(Task(name: 'Organize Event', dueDate: DateTime.now(), mentalLoad: 35));


  runApp(MyApp());
}
```

## Resources

- [Install Everything to run the app. Flutter, VSCode and AndroidStudio](https://docs.flutter.dev/get-started/install)

- [Git Cheat Sheet](https://education.github.com/git-cheat-sheet-education.pdf)

- [Material Design - TextTheme Class](https://api.flutter.dev/flutter/material/TextTheme-class.html)
- [Dart Language Overview](https://dart.dev/language)
- [Learn Flutter](https://flutter.dev/learn)
- [Building your first Flutter App](https://codelabs.developers.google.com/codelabs/first-flutter-app-pt1/#0)


##  Data Info

All Data lives in `globals.dart`. Access users and tasks via
```dart
import 'globals.dart' as globals;

globals.addUser(globals.user0);

for (User user in globals.globalUsers.values) {
    // Do something
}

```
Globals.dart:
```dart
library globals;

import 'package:loadbuster/main.dart';

var globalUsers = Map<String, User>();

void addUser(User user) {
  globalUsers[user.id] = (user);
}

User user0 = User(name: 'Adam');
User user1 = User(name: 'Frank');
User user2 = User(name: 'Ada');

var globalTags = Set<Tag>();

Task? taskToEdit;

DateTime? limitToEdit;
```


Data Structure:

```dart

// ...

class User {
  // Members:
  String name;
  String id;

  var tasks = Map<String,Task>(); // String here is the id created by uuid.
    // Map containing the user's tasks. Specific tasks can be acceses with task.id:
    // tasks[task.id]
    // See addTask method for example.

  var mentalLoadLimits = Map<DateTime, int>; // Limit stored for each Day
    // Map containing the user's ML Limit. Specific limits should be acceses by their date:
    // mentalLoadLimits[DateTime]
    // TODO ! not implemented !

  User({
    // Constructor
    this.name = 'Default',
    this.id = 'Default',
  }) {
    id = uuid.v4(); // Assign unique id on creation.
  }
  
  // Methods:
  void addTask(Task task) {
    tasks[task.id] = task;
  }
  void removeTask(Task task) {
    tasks.remove(task.id);
  }
}

class Task {
  // Members:
  String id;
  String name;
  // Todo: implement more members like duedate, ML score, etc.

  Task({
    // Constructor
    this.name = 'Default',
    this.id = 'Default',
  }) {
    id = uuid.v4(); // Assign unique id to task on creation.
  }
}


```

 ## Coding Nuggets
 - If you need to scroll through something, ListView and GridView should do the job. If you need more functionality or control, use underlying Slivers.


## Included Packages:

See pubspec.yaml

- contained_tab_bar_view: ^0.8.0
- provider: ^6.1.2
- fl_chart: ^0.69.2
- table_calendar: ^3.1.2
- uuid: ^4.4.2


## Package Candidates

### Layout and Navigation

- [flutter_layout_grid](https://pub.dev/packages/flutter_layout_grid)
    A powerful grid layout system for Flutter, optimized for complex user interface design.
- [boxy](https://pub.dev/packages/boxy)
    Boxy is a Flutter package created to overcome the limitations of built-in layout widgets, it provides utilities for flex, custom multi-child layouts, dynamic widget inflation, slivers, and more!
- [flutter_flavor](https://pub.dev/packages/flutter_flavor)
    Could be used for A/B Testing
- [easy_stepper](https://pub.dev/packages/easy_stepper)
    A fully customizable, beautiful and easy to use stepper widgets with different variations.
- [buttons_tabbar](https://pub.dev/packages/buttons_tabbar)
    Buttons TabBar is an open-source Flutter package that provides a tabbar where each tab indicator is a toggle button. It allows you to create interactive and customizable tab bars for your Flutter applications.
- [google_nav_bar](https://fluttergems.dev/packages/google_nav_bar/)
    A modern google style nav bar which could be use as a bottom navigation bar or tabbar, the design strictly follows the cuberto UI/UX on dribbble.
- [contained_tab_bar_view](https://pub.dev/packages/contained_tab_bar_view)
    ContainedTabBarView encapsulates TabController, TabBar and TabBarView into a single, easy to use Widget and lets you customize its appearance without worrying about internal workings of "TabBar ecosystem".
- [tab_container](https://pub.dev/packages/tab_container)
    Tab view/carousel widget with a beautifully animated indicator and simple usage. Just pass in a list of children and a list of tabs and it will handle the rest, or you can customise by using a TabController, changing the tab side, adding color(s), and much more.
- [sliver_tools](https://pub.dev/packages/sliver_tools)
    A set of useful [sliver](https://docs.flutter.dev/ui/layout/scrolling/slivers) tools that are missing from the flutter framework. For Scrolling.
- [expand_widget](https://pub.dev/packages/expand_widget)
    This Dart package offers developers a streamlined library of Flutter widgets, useful for expanding widgets and text views, when users interact with them.
- [page_transition](https://pub.dev/packages/page_transition)
    This package gives you beautiful page transitions.
- [expansion_tile_group](https://pub.dev/packages/expansion_tile_group)
    his package overcomes the limitations of the standard ExpansionTile widget by incorporating highly customizable widgets that fully extends its functionality. These widgets can be seamlessly grouped and their interactions easily managed, offering you unparalleled control and flexibility.
- [expandable_page_view](https://pub.dev/packages/expandable_page_view)
    A PageView widget adjusting its height to currently displayed page. It accepts the same parameters as classic PageView.


### Calendar and DateTime Handling

- [scrollable_clean_calendar](https://pub.dev/packages/scrollable_clean_calendar)
- [table_calendar](https://fluttergems.dev/packages/table_calendar/)
- [calendar_view](https://pub.dev/packages/calendar_view)

- [easy_date_timeline](https://pub.dev/packages/easy_date_timeline)
    EasyDateTimeLinePicker is a customizable date and time picker widget for Flutter applications. It provides a horizontal timeline interface for selecting dates, with various customization options for appearance and behavior.
- [omni_datetime_picker](https://pub.dev/packages/omni_datetime_picker)
    A DateTime picker that lets user select a date and the time, with start & end as a range.
- [custom_date_range_picker](https://pub.dev/packages/custom_date_range_picker)
- [flutter_date_range_picker](https://pub.dev/packages/flutter_date_range_picker)
- [board_datetime_picker](https://pub.dev/packages/board_datetime_picker)
    It is both a calendar and a picker, offering a variety of options as a package.
- [calendar_date_picker2](https://pub.dev/packages/calendar_date_picker2)
    A lightweight and customizable calendar picker based on Flutter CalendarDatePicker, with support 


### User Input

- [toggle_switch](https://pub.dev/packages/toggle_switch)
- [flutter_colorpicker](https://fluttergems.dev/packages/flutter_colorpicker/)
    HSV(HSB)/HSL/RGB/Material color picker inspired by all the good design for your amazing flutter apps.
- [flex_color_picker](https://pub.dev/packages/flex_color_picker)
- [feedback](https://pub.dev/packages/feedback)
- [flutter_rating_bar](https://pub.dev/packages/flutter_rating_bar)
    Might be able to reuse this one as MentalLoadScore Inupt Widget
- [animated_toggle_switch](https://pub.dev/packages/animated_toggle_switch)
- [slide_action](https://pub.dev/packages/slide_action)
    Slide action is a simple to use widget where the user has to slide to perform an action.
- [choice](https://pub.dev/packages/choice)
- [input_quantity](https://pub.dev/packages/input_quantity)
    Flutter widget for quantity input. Increase or decrease the input value by pressing the button.
- [bottom_picker](https://pub.dev/packages/bottom_picker)
    Easy way to display bottom picker item or date/time picker
- [circular_menu](https://pub.dev/packages/circular_menu)
- [multi_dropdown](https://pub.dev/packages/multi_dropdown)
    The MultiSelect Dropdown for Flutter is a powerful and customizable widget that empowers you to effortlessly manage and search through multiple items in a dropdown list. Customize the dropdown with your own style, and use the controller to programmatically control the dropdown.
- [group_button](https://pub.dev/packages/group_button)
    Flutter widget to create a group of buttons fast 🚀
- [dropdown_search](https://pub.dev/packages/dropdown_search)
    Can also be used as dropdown select menu
- [drop_down_list](https://pub.dev/packages/drop_down_list)
- [textfield_tags](https://pub.dev/packages/textfield_tags)
    Textfield_tags is a widget that allows developers to create tags inside a textfield.
- [action_slider](https://pub.dev/packages/action_slider)
    A slider to confirm actions and provide feedback on the success of these after subsequent loading.


### Visualization and Animations

- [fl_chart](https://pub.dev/packages/fl_chart)
- [font_awesome_flutter](https://pub.dev/packages/font_awesome_flutter)
    The free [Font Awesome](https://fontawesome.com/icons) Icon pack available as set of Flutter Icons - based on font awesome version 6.5.1.
- [ionicons](https://pub.dev/packages/ionicons)
    This package includes 1332 icons of [Ionicons](https://ionicons.com/)
- [showcaseview](https://fluttergems.dev/packages/showcaseview/)
    To Showcase/Highlight widgets step by step.
- [smooth_page_indicator](https://pub.dev/packages/smooth_page_indicator)
- [badges](https://pub.dev/packages/badges)
    Display small number icons. (like unread messages)
- [confetti](https://pub.dev/packages/confetti)
    Blast some confetti all over the screen and celebrate user achievements!
- [another_flushbar](https://pub.dev/packages/another_flushbar)
- [awesome_snackbar_content](https://pub.dev/packages/awesome_snackbar_content)
- [gauge_indicator](https://pub.dev/packages/gauge_indicator)
    Animated, highly customizable, open-source Flutter gauge indicator widget.
- [slide_countdown](https://pub.dev/packages/slide_countdown)
    A Flutter package to create easy slide animation countdown / countup timer
- [add_to_cart_animation](https://pub.dev/packages/add_to_cart_animation)
- [dotted_line](https://pub.dev/packages/dotted_line)


### Lists

- [grouped_list](https://pub.dev/packages/grouped_list)
- [sticky_grouped_list](https://pub.dev/packages/sticky_grouped_list)
- [responsive_grid_list](https://pub.dev/packages/responsive_grid_list)
- [loading_more_list](https://pub.dev/packages/loading_more_list)
    A loading more list which supports ListView,GridView,WaterfallFlow and Slivers.
- [animated_list_plus](https://pub.dev/packages/animated_list_plus)
    List Feature with dragable order for priority!
    ImplicitlyAnimatedReorderableList

- [card_swiper](https://pub.dev/packages/card_swiper)
    Swiper/Carousel for flutter, with multiple layouts, infinite loop. Compatible with Android & iOS.
- [flutter_carousel_widget](https://pub.dev/packages/flutter_carousel_widget)
    A customizable carousel widget for Flutter, offering features such as infinite scrolling, auto-scrolling, custom child widgets, pre-built indicators, expandable child widgets, auto-sized child support, and enlarged center page.


### Popups and Highlights

- [popver](https://pub.dev/packages/popover)
    A popover is a transient view that appears above other content onscreen when you tap a control or in an area.
- [info_popup](https://pub.dev/packages/info_popup)
    The info_popup package allows you to easily show a simple, customizable popup on your wrapped widget. The highlight feature, which can be activated at will, helps draw the user's attention to the desired location.


### Coding

- [diffutil_dart](https://pub.dev/packages/diffutil_dart)
    Calculate the difference between two lists.
- [navigation_history_observer](https://pub.dev/packages/navigation_history_observer)
    The successor to smart_select and chips_choice with cleaner, more flexible, and composable API for creating inline or prompted choice widgets with single or multiple selection.
- [jiffy](https://pub.dev/packages/jiffy)
    Jiffy is a Flutter (Android, IOS and Web) date time package for parsing, manipulating, querying and formatting dates and time
- [logger](https://pub.dev/packages/logger)
- [faker](https://pub.dev/packages/faker)
    A library for Dart that generates fake data.
- [firebase_analystics](https://fluttergems.dev/packages/firebase_analytics/)
    Flutter plugin for Google Analytics for Firebase, an app measurement solution that provides insight on app usage and user engagement on Android and iOS.
- [uuid](https://pub.dev/packages/uuid)


### No Category

- [timelines_plus](https://pub.dev/packages/timelines_plus)
- [super_drag_and_drop](https://pub.dev/packages/super_drag_and_drop)
- [keyboard_dismisser](https://pub.dev/packages/keyboard_dismisser)
    A simple Flutter package to hide the keyboard when performing a gesture outside of it.
- [math_expressions](https://pub.dev/packages/math_expressions)
- [vibration](https://pub.dev/packages/vibration)
    A plugin for handling Vibration API on iOS, Android, and web. API docs.

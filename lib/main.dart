import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:contained_tab_bar_view/contained_tab_bar_view.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:input_quantity/input_quantity.dart';
import 'package:uuid/uuid.dart';
import 'package:intl/intl.dart';
import 'dart:math';

import 'globals.dart' as globals;

var uuid = Uuid();

final DateFormat dateFormatter = DateFormat('yyyy-MM-dd');

double movingAverage(List<Task> tasks, len) {
  while (tasks.length > len) {
    tasks.removeAt(0);
  }
  double sum = 0;

  for (Task task in tasks) {
    sum += task.mentalLoad;
  }
  if (tasks.length == 0) {
    return sum; // Avoid division by zero
  } else {
    return sum/tasks.length;
  }
}

Widget getVariation() {
  switch (globals.variation) {
    case 'A':
      return MyHomePageA();
    case 'B':
    return MyHomePageB();
    default:
    throw UnimplementedError("No Homepage Widget for Variation ${globals.variation}.");
  }
}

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
    globals.user0.addTask(Task(name: 'Empty Bin', dueDate: DateTime.now().add(Duration(days: i)), mentalLoad: (5+Random().nextInt(10)).toDouble()));
  }

  for (var i = -10; i <= 10; i += 3) {
    globals.user0.addTask(Task(name: 'Call Mother', dueDate: DateTime.now().add(Duration(days: i)), mentalLoad: (25+Random().nextInt(10)).toDouble()));
    globals.user1.addTask(Task(name: 'Vacuum', dueDate: DateTime.now().add(Duration(days: i)), mentalLoad: (15+Random().nextInt(10)).toDouble()));
  }

  globals.user0.addTask(Task(name: 'Organize Event', dueDate: DateTime.now(), mentalLoad: 35));


  runApp(MyApp());
}

// Data Structure:

class Tag {
  // Each Tag has a name and a color.
  // Make sure it is compatible with https://pub.dev/packages/textfield_tags if you use it.
  // TODO: not implemented.
  String? name; // Initialize string variable name as null.
  Color? color;

  Tag(this.name, this.color);
}

class Task {
  String id;
  String name;
  String description;

  DateTime? dueDate;
  double mentalLoad;
  // Duration duration;
  bool? finished;
  Color? color;
  // Set <Tag> tags = <Tag>{}; // Use Set, because each task can have only one of each Tag.
  // TODO: Implement tags

  Task({
    // Constructor
    this.name = '',
    this.id = '',
    this.description = '',
    this.dueDate,
    this.mentalLoad = 0,
    this.color,
    this.finished = false,
    
  }) {
    id = uuid.v4(); // Assign unique id to task on creation.
    dueDate ??= DateUtils.dateOnly(DateTime.now());
    int generatedColor = Random().nextInt(Colors.primaries.length);
    color = Colors.primaries[generatedColor];
  }

  /* void addTags(List<Tag> newTags) {
    tags.addAll(newTags);
    globals.globalTags.addAll(newTags);
  }

  void removeTags(List<Tag> lTags) {
    tags.removeAll(lTags);

  }

  List<Tag> getTags() {
    return tags.toList();
  } */

}

class User {
  String name;
  String id;
  Color color;
  var tasks = Map<String, Task>(); // String here is the id created by uuid.
  // Map containing the user's tasks. Specific tasks can be acceses with task.id:
  // tasks[task.id]
  // OR via the values of the Map. Something like
  // for (Task task in user.tasks.values) { Do Something... }


  var mentalLoadLimits = Map<DateTime, double>(); // Limit stored for each Day
  // Map containing the user's ML Limit. Specific limits should be acceses by their date:
  // mentalLoadLimits[DateTime]
  // OR via the values of the Map. Something like
  // for (double limit in user.mentalLoadLimits.values) { Do Something... }

  var taskHistory = <String, List<Task>>{};
  // Map cotaining the user's history of tasks. <Taskname, Task>
  // User methods to access and edit.

  User({
    // Constructor
    this.name = 'Default',
    this.id = 'Default',
    this.color = Colors.grey,
  }) {
    id = uuid.v4(); // Assign unique id on creation.
  }

  void addTask(Task task) {
    tasks[task.id] = task;
  }

  void removeTask(Task task) {
    tasks.remove(task.id);
  }

  void finishTask(Task task) {
    task.finished = true;
    taskHistory[task.name]!.add(task);
    tasks.remove(task.name);
  }


  double getMentalLoad(DateTime date) {
    double mentalLoad = 0.0;
    for (Task task in tasks.values) {
      if (DateUtils.isSameDay(task.dueDate, date)) {
        mentalLoad += task.mentalLoad;
      }
    }
    return mentalLoad;
  }

  double getMentalLoadLimit(DateTime date) {
    double  limit = 0;
    mentalLoadLimits.forEach((d, l) {
      if (DateUtils.isSameDay(date, d)) limit = l;
    });
    return limit;
  }

  void setMentalLoadLimit(DateTime date, double limit) {
    mentalLoadLimits[date] = limit;
  }

  int getNumTasks(DateTime date) {
    int num = 0;
    for (Task task in tasks.values.where((t) => DateUtils.isSameDay(t.dueDate, date))) {
      num++;
    }
    return num;
  }
}




// Widgets:

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => MyAppState(),
      child: MaterialApp(
        title: 'Namer App',
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        ),
        debugShowCheckedModeBanner: false,
        home: getVariation(),
      ),
    );
  }
}

class MyAppState extends ChangeNotifier {

  var selectedPageIndex = 0;

  MyAppState() {
    // Class constructor. Runs on init.

    // Example Data

    print("global Users:");
    for (User user in globals.globalUsers.values) {
      print(user.name);
    }
    print("global Tasks:");
    for (Task task in globals.globalUsers.values.first.tasks.values) {
      print(task.name);
    }

    notifyListeners(); // Don't know it this is necessary.
  }

  void setSelectedPageIndex(int idx) {
    selectedPageIndex = idx;
    notifyListeners();
  }
}

class MyHomePageA extends StatefulWidget {
  @override
  State<MyHomePageA> createState() => _MyHomePageAState();
}

class _MyHomePageAState extends State<MyHomePageA> {
  // Here the app decides which page to show.
  @override
  Widget build(BuildContext context) {
    var appState = context.watch<MyAppState>(); // appState variable isn't really used. Use globals instead.
    
    return LayoutBuilder(builder: (context, constraints) {
      return Carousel();
      });
  }
}

class MyHomePageB extends StatefulWidget {
  @override
  State<MyHomePageB> createState() => _MyHomePageBState();
}

class _MyHomePageBState extends State<MyHomePageB> {
  // Here the app decides which page to show.
  @override
  Widget build(BuildContext context) {
    var appState = context.watch<MyAppState>(); // appState variable isn't really used. Use globals instead.
    
    return LayoutBuilder(builder: (context, constraints) {
      return Scaffold(
        body: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(height: 30),
            InkWell(
              child: Column(
                children: [
                  Text("My Mental Load Today: ${globals.user0.getMentalLoad(DateTime.now()).toInt()}", style: TextStyle(fontSize: 20)),
                  MyMLGraphWidget(displayDate: DateTime.now(),),
                ],
              ),
              onTap: () {
                print('Tapped MyMl!');
                globals.AppBarTitle = 'My Mental Load';
                Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => DetailedViewForVariantB(body: MyML())),
                  ).then((_) {setState(() {});});
                
              }
            ),
            Divider(),
            InkWell(
              child: Column(
                children: [
                  Text("Our Mental Load", style: TextStyle(fontSize: 20)),
                  OurMLPieChartWidget(displayDate: DateTime.now(), totalML: totalML(DateTime.now())),
                ],
              ),
              onTap: () {
                print('Tapped OurML!');
                globals.AppBarTitle = 'Our Mental Load';
                Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => DetailedViewForVariantB(body: OurML())),
                  ).then((_) {setState(() {});});
              }
            ),
            Divider(),
            InkWell(
              child: Column(
                children: [
                  Text("Calendar", style: TextStyle(fontSize: 20)),
                  ReducedCalendar(),
                ],
              ),
              onTap: () {
                print('Tapped Calendar!');
                globals.AppBarTitle = 'My Calendar';
                Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => DetailedViewForVariantB(body: Calendar())),
                  ).then((_) {setState(() {});});
              }
            ),
          ],
        ),
      );
    });
  }
}

class DetailedViewForVariantB extends StatelessWidget {
  const DetailedViewForVariantB({
    super.key,
    required this.body,
  });

  final Widget body;

  @override
  Widget build(BuildContext context) {

    String title = globals.AppBarTitle;

    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(
          leading: InkWell(
            onTap: () {
              Navigator.pop(context);
            },
            child: Icon(
              Icons.arrow_back,
              color: Colors.black,
            ),
          ),
          title: Text(
            title,
            style: TextStyle(
              color: Colors.black, fontSize: 26, fontWeight: FontWeight.bold),
          ),
        ),
        body: body,
      )
    );
  }
}

class Carousel extends StatelessWidget {
  // Contains three Carousel pages MyML, OurML, and Calendar.
  const Carousel({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Ghostbusters',
          style: TextStyle(
              color: Colors.black, fontSize: 30, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: ContainedTabBarView(
        tabs: [
          Text('My ML', style: TextStyle(color: Colors.black)),
          Text('Our ML', style: TextStyle(color: Colors.black)),
          Text('Calendar', style: TextStyle(color: Colors.black)),
        ],
        views: [
          MyML(),
          OurML(),
          Calendar(),
        ],
      ),
    );
  }
}

class MyMLHistory extends StatefulWidget {

  @override

  State<MyMLHistory> createState() => _MyMLHistoryState();

}



class _MyMLHistoryState extends State<MyMLHistory> {
  @override
  Widget build(BuildContext context) {
    var appState = context.watch<MyAppState>();

    var displayRange = 6;

    List<FlSpot> generateMLSpots() {
      DateTime end = DateTime.now();
      DateTime start = end.add(Duration(days: -displayRange));

      return [ for (var d = -displayRange; d <= 0; d++) 
        FlSpot(d.toDouble(), globals.globalUsers[globals.user0.id]!.getMentalLoad(end.add(Duration(days: d)))) ];
    }

    List<FlSpot> generateMLLimitsSpots() {
      DateTime end = DateTime.now();
      DateTime start = end.add(Duration(days: -displayRange));

      return [ for (var d = -displayRange; d <= 0; d++) 
        FlSpot(d.toDouble(), globals.globalUsers[globals.user0.id]!.getMentalLoadLimit(end.add(Duration(days: d)))) ];
    }

    List<LineChartBarData> _getLineBarsData() {
      return [
        LineChartBarData(
          spots: generateMLSpots()
        ),
        LineChartBarData(
          spots: generateMLLimitsSpots(),
          color: Colors.red,
        )];
    }

    List<LineChartBarData> data = _getLineBarsData();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'My History',
          style: TextStyle(
            color: Colors.black, fontSize: 26, fontWeight: FontWeight.bold),
        ),
      ),
      body: Column(
        children: [
          SizedBox(height: 60),
          Padding(
            padding: const EdgeInsets.all(30.0),
            child: AspectRatio(
              aspectRatio: 2.0,
              child: LineChart(
                LineChartData(
                  minY: 0,
                  maxY: 100,
                  lineBarsData: data,
                  gridData: FlGridData(
                    show: true,
                    horizontalInterval: 20,
                    verticalInterval: 1,
                  ),
                  titlesData: FlTitlesData(
                    show: true,
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: getTitles,
                        reservedSize: 38,
                        interval: 1,
                      ),
                    ),
                    leftTitles: const AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 40,
                        interval: 20,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          // Legend Row below the chart
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 30.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Legend for Mental Load
                Row(
                  children: [
                    Container(
                      width: 20,
                      height: 20,
                      color: Colors.blue, // Change to match line color
                    ),
                    SizedBox(width: 5),
                    Text("Mental Load"),
                  ],
                ),
                SizedBox(width: 20),
                // Legend for Mental Load Limit
                Row(
                  children: [
                    Container(
                      width: 20,
                      height: 20,
                      color: Colors.red, // Change to match line color
                    ),
                    SizedBox(width: 5),
                    Text("Mental Load Limit"),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}



// MyML is the first Carousel Page.

class MyML extends StatefulWidget {
  @override
  State<MyML> createState() => _MyMLState();
}

BarChartGroupData generateGroupData(DateTime date) {
  List<Task> tasks = globals.user0.tasks.values.where((task) => DateUtils.isSameDay(task.dueDate, date)).toList();
  List<BarChartRodData> rods = [];
  double width = 60;
  double y = 0.0;
  for (Task task in tasks) {
    rods.add(BarChartRodData(
      fromY: y,
      toY: y+task.mentalLoad,
      color: task.color,
      width: width,
      borderRadius: BorderRadius.zero,
    ));
    y += task.mentalLoad;
  }

  if (y < globals.user0.getMentalLoadLimit(date)+10) {
    // Fill up chart with transparent Rod to extend y range to include ML Limit.
    rods.add(BarChartRodData(
      fromY: y,
      toY: globals.user0.getMentalLoadLimit(date) + 10,
      color: Colors.white.withOpacity(0),
      width: width,
      borderRadius: BorderRadius.zero,
    ));
  }

  return BarChartGroupData(
    x: 0,
    groupVertically: true,
    barRods: rods,
  );
}


class _MyMLState extends State<MyML> {
  
  DateTime? displayDate;

  @override
  void initState() {
    displayDate = DateTime.now();
    super.initState();
  }

  Color getColor(User user, DateTime date) {
    if (user.getMentalLoad(date) > user.getMentalLoadLimit(date)) {
      return Colors.red;
    } else {
      return user.color;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      // TODO: Implement Graphs and Buttons
      children: [
        Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                onPressed: () {
                  displayDate = displayDate!.add(Duration(days: -1));
                  setState(() {});
                },
                icon: Icon(Icons.arrow_back_ios_new)),
              Text(
              dateFormatter.format(displayDate!),
              style: TextStyle(fontSize: 30)),
              IconButton(
                onPressed: () {
                  displayDate = displayDate!.add(Duration(days: 1));
                  setState(() {});
                },
                icon: Icon(Icons.arrow_forward_ios)),
            ], 
          )
        ),
        MyMLGraphWidget(displayDate: displayDate),
        Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
          children: [
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => MyMLHistory()),
                  ).then((_) {setState(() {});}); // Update widget on return.
              },
              child: Text('History')),
            SizedBox(width: 30),
            ElevatedButton(
              onPressed: () {
                globals.limitToEdit = displayDate;
                Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => MLLimitEditor()),
                  ).then((_) {setState(() {}); globals.taskToEdit = null;}); // Update widget on return.
              },
              child: Text('Limit', style: TextStyle(color: Colors.red),)
            ),
            SizedBox(width: 30),
            Text('Total: ${globals.user0.getMentalLoad(displayDate!).toInt()}/${globals.user0.getMentalLoadLimit(displayDate!).toInt()}',
              style: TextStyle(color: getColor(globals.user0, displayDate!)),
            ),
          ],
        ),
        SizedBox(height: 10),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(8),
            children: <Widget>[
              for (Task task in globals.user0.tasks.values)
              if (DateUtils.isSameDay(task.dueDate, displayDate))
              Container(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 12.0,
                    vertical: 4.0,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(),
                    borderRadius: BorderRadius.circular(12.0),
                    color: task.color,
                  ),
                  child: ListTile(
                    onTap: () {
                      globals.taskToEdit = task;
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => TaskEditor2()),
                      ).then((_) {setState(() {});}); // Update widget on return.
                    },
                    title: Builder(builder: (context) {
                      if (task.finished == true) {
                        return Text('${task.name}', style: TextStyle(color: Colors.white, decoration: TextDecoration.lineThrough));
                      } else {
                        return Text('${task.name}', style: TextStyle(color: Colors.white),);
                      }
                    }),
                    trailing: Text('${task.mentalLoad.toInt()}', style: TextStyle(color: Colors.white, fontSize: 18)),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class MyMLGraphWidget extends StatelessWidget {
  const MyMLGraphWidget({
    super.key,
    required this.displayDate,
  });

  final DateTime? displayDate;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
     aspectRatio: 1.66,
     child: Padding(
       padding: EdgeInsets.all(16),
       child: LayoutBuilder(
         builder: (context, constraints) {
           return BarChart(
             BarChartData(
              minY:0,
               alignment: BarChartAlignment.center,
               barTouchData: BarTouchData(enabled: false),
               gridData: FlGridData(
                show: true,
                horizontalInterval: 10,
                verticalInterval: 200,
               ),
               borderData: FlBorderData(show: false),
               titlesData: FlTitlesData(
                 show: true,
                 bottomTitles: AxisTitles(
                   sideTitles: SideTitles(
                     showTitles: false,
                   ),
                 ),
                 leftTitles: AxisTitles(
                   sideTitles: SideTitles(
                     showTitles: true,
                     reservedSize: 40,
                     interval: 10,
                     // getTitlesWidget: leftTitles,
                   ),
                 ),
                 topTitles: const AxisTitles(
                   sideTitles: SideTitles(showTitles: false),
                 ),
                 rightTitles: const AxisTitles(
                   sideTitles: SideTitles(showTitles: false),
                 ),
               ),
               barGroups: [generateGroupData(displayDate!)], // The actual data to be graphed
             extraLinesData: ExtraLinesData(
               extraLinesOnTop: true,
               horizontalLines: [
                 if (globals.user0.tasks.values.where((task) => DateUtils.isSameDay(task.dueDate, displayDate!)).isNotEmpty)
                 HorizontalLine(
                 y: globals.user0.getMentalLoadLimit(displayDate!),
                 strokeWidth: 5,
                 strokeCap: StrokeCap.round,
                 color: Colors.red,
                 dashArray: [5, 10],
                 label: HorizontalLineLabel(
                   show: true,
                   alignment: Alignment(-0.7, -0.8),
                   padding: EdgeInsets.all(10),
                   style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                   labelResolver: (line) => 'Limit: ${globals.user0.getMentalLoadLimit(displayDate!).toInt().toString()}',
                 )
                 )],
             ),  
             )
           );
         }),
       ),
            );
  }
}


Widget getTitles(double value, TitleMeta meta) {
  // Helper widget for generating the axis titles.
  const style = TextStyle(
    color: Colors.black,
    fontWeight: FontWeight.bold,
    fontSize: 14,
  );

  DateTime now = DateTime.now();
  value = now.weekday-1+value;
  // -1 because datetime.weekday starts at 1 for monday
  // +value because value is originally negative.

  Widget text;
  switch (value.toInt() % 7) {
    case 0:
      text = const Text('Mon', style: style);
      break;
    case 1:
      text = const Text('Tue', style: style);
      break;
    case 2:
      text = const Text('Wed', style: style);
      break;
    case 3:
      text = const Text('Thu', style: style);
      break;
    case 4:
      text = const Text('Fri', style: style);
      break;
    case 5:
      text = const Text('Sat', style: style);
      break;
    case 6:
      text = const Text('Sun', style: style);
      break;
    default:
      text = const Text('UNDEF', style: style);
      break;
  }
  return SideTitleWidget(
    axisSide: meta.axisSide,
    space: 16,
    child: text,
  );
}

// OurML is the Second Carousel Widget.

class OurML extends StatefulWidget {
  @override
  State<OurML> createState() => _OurMLState();
}

// Helper function
String formatPercent(double num, double den) { return "${(num/den*100).toInt()}%"; }
//Helper function
Color getColor(User user, DateTime date) {
    // Helper function. Return red if mental load exceeds the limit.
    // Otherwise returns the user.color.
    if (user.getMentalLoad(date) > user.getMentalLoadLimit(date)) {
      return Colors.red;
    } else {
      return user.color;
    }
  }

double totalML(DateTime displayDate) {
  double totalML = 0;
    for (User user in globals.globalUsers.values) {
      totalML += user.getMentalLoad(displayDate!);
    }
  return totalML;
  }

class _OurMLState extends State<OurML> {
  // Second Carousel Page: OurML shows Pie Chart
  DateTime? displayDate;


  @override
  void initState() {
    displayDate = DateTime.now();
    super.initState();
  }
  @override
  Widget build(BuildContext context) {

    return Column(
      children: [
        Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                onPressed: () {
                  displayDate = displayDate!.add(Duration(days: -1));
                  setState(() {});
                },
                icon: Icon(Icons.arrow_back_ios_new)),
              Text(
              dateFormatter.format(displayDate!),
              style: TextStyle(fontSize: 30)),
              IconButton(
                onPressed: () {
                  displayDate = displayDate!.add(Duration(days: 1));
                  setState(() {});
                },
                icon: Icon(Icons.arrow_forward_ios)),
            ], 
          )
        ),
        OurMLPieChartWidget(displayDate: displayDate, totalML: totalML(displayDate!)),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [ for (User user in globals.globalUsers.values)
            Padding(
              padding: const EdgeInsets.only(bottom:8.0),
              child: Text('${user.name}: ${user.getMentalLoad(displayDate!).toInt()}/${user.getMentalLoadLimit(displayDate!).toInt()}   ',
                  style: TextStyle(color: getColor(user, displayDate!),),
                ),
            ),
          ],
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(8),
            children: <Widget>[
              for (User user in globals.globalUsers.values)
              for (Task task in user.tasks.values)
              if (DateUtils.isSameDay(task.dueDate, displayDate))
              Container(
                  margin: const EdgeInsets.symmetric(
                    horizontal: 12.0,
                    vertical: 4.0,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(),
                    borderRadius: BorderRadius.circular(12.0),
                    color: task.color,
                  ),
                  child: ListTile(
                    onTap: () {
                      globals.taskToEdit = task;
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => TaskEditor2()),
                      ).then((_) {setState(() {});}); // Update widget on return.
                    },
                    leading: Text('${user.name}', style: TextStyle(fontSize: 15),),
                    title: Builder(builder: (context) {
                      if (task.finished == true) {
                        return Text('${task.name}', style: TextStyle(color: Colors.white, decoration: TextDecoration.lineThrough));
                      } else {
                        return Text('${task.name}', style: TextStyle(color: Colors.white),);
                      }
                    }),
                    trailing: Text('${task.mentalLoad.toInt()}', style: TextStyle(color: Colors.white, fontSize: 18)),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class OurMLPieChartWidget extends StatelessWidget {
  const OurMLPieChartWidget({
    super.key,
    required this.displayDate,
    required this.totalML,
  });

  final DateTime? displayDate;
  final double totalML;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1.3,
        child: PieChart(
          PieChartData(
            centerSpaceRadius: 0.0,
            sections: [
            // The actual data. List of <PieChartSectionData>
            for (User user in globals.globalUsers.values)
            
            PieChartSectionData(
              value: user.getMentalLoad(displayDate!),
              color: getColor(user, displayDate!),
              title: '${user.name}\n${formatPercent(user.getMentalLoad(displayDate!), totalML)}',
              radius: 90.0, 
    
            ),
          ]),
        ),
    );
  }
}


// Third Carousel Page: Calendar Needs to be StatefulWidget for Calendar.

class Calendar extends StatefulWidget {
  @override
  _Calendar createState() => _Calendar();
}

class _Calendar extends State<Calendar> {
  late final ValueNotifier<List<Task>> _selectedEvents;
  CalendarFormat _calendarFormat = CalendarFormat.month;
  RangeSelectionMode _rangeSelectionMode = RangeSelectionMode
      .toggledOff; // Can be toggled on/off by longpressing a date
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  DateTime? _rangeStart;
  DateTime? _rangeEnd;

  @override
  void initState() {
    super.initState();

    _selectedDay = _focusedDay;
    _selectedEvents = ValueNotifier(_getEventsForDay(_selectedDay!));
  }

  @override
  void dispose() {
    _selectedEvents.dispose();
    super.dispose();
  }

  List<Task> _getEventsForDay(DateTime day) {
    final events = <Task>[];
    globals.globalUsers[globals.user0.id]!.tasks.values.forEach((task) {
      print("task.dueDate = ${task.dueDate}, day = ${day}, isSameDay = ${DateUtils.isSameDay(task.dueDate, day)}");
      if (DateUtils.isSameDay(task.dueDate, day)) {
        print("task = ${task.name}, date = ${task.dueDate}");
        events.add(task);
      }
    });
    print("in _getEventsForDay: events = ${events}");
    return events;
  }

  List<Task> _getEventsForRange(DateTime start, DateTime end) {
    final days = daysInRange(start, end);
    return [
      for (final d in days) ..._getEventsForDay(d),
    ];
  }

  // Returns a list of [DateTime] objects from [first] to [last], inclusive.
  List<DateTime> daysInRange(DateTime first, DateTime last) {
    final dayCount = last.difference(first).inDays + 1;
    return List.generate(
      dayCount,
      (index) => DateTime.utc(first.year, first.month, first.day + index),
    );
  }

 void _onDaySelected(DateTime selectedDay, DateTime focusedDay) {
    if (!isSameDay(_selectedDay, selectedDay)) {
      setState(() {
        _selectedDay = selectedDay;
        _focusedDay = focusedDay;
        _rangeStart = null; // Important to clean those
        _rangeEnd = null;
        _rangeSelectionMode = RangeSelectionMode.toggledOff;
      });

      _selectedEvents.value = _getEventsForDay(selectedDay);
    }
  }

  void _onRangeSelected(DateTime? start, DateTime? end, DateTime focusedDay) {
    setState(() {
      _selectedDay = null;
      _focusedDay = focusedDay;
      _rangeStart = start;
      _rangeEnd = end;
      _rangeSelectionMode = RangeSelectionMode.toggledOn;
    });

    // `start` or `end` could be null
    if (start != null && end != null) {
      _selectedEvents.value = _getEventsForRange(start, end);
    } else if (start != null) {
      _selectedEvents.value = _getEventsForDay(start);
    } else if (end != null) {
      _selectedEvents.value = _getEventsForDay(end);
    }
  }

  @override
  Widget build(BuildContext context) {
    var appState = context.watch<MyAppState>();
    return Scaffold(
      body: Column(
        children: [
          TableCalendar<Task>(
            firstDay: DateTime.now().add(Duration(days: -60)),
            lastDay: DateTime.now().add(Duration(days: 60)),
            focusedDay: _focusedDay,
            selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
            rangeStartDay: _rangeStart,
            rangeEndDay: _rangeEnd,
            rangeSelectionMode: _rangeSelectionMode,
            eventLoader: _getEventsForDay,
            startingDayOfWeek: StartingDayOfWeek.monday,
            calendarStyle: CalendarStyle( // Use `CalendarStyle` to customize the UI
              outsideDaysVisible: false,
            ),
            calendarFormat: _calendarFormat,
            onDaySelected: _onDaySelected,
            onRangeSelected: _onRangeSelected,
            onFormatChanged: (format) {
              if (_calendarFormat != format) {
                setState(() { // Update Calendar Format
                  _calendarFormat = format;
                });
              }
            },
            onPageChanged: (focusedDay) {
              // No need to call `setState()` here
              _focusedDay = focusedDay;
            },
          ),
          SizedBox(height: 20),
          Expanded(
            child: ValueListenableBuilder<List<Task>>(
                valueListenable: _selectedEvents,
                builder: (context, value, _) {
                  return ListView.builder(
                    itemCount: value.length,
                    itemBuilder: (context, index) {
                      return Container(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 12.0,
                          vertical: 4.0,
                        ),
                        decoration: BoxDecoration(
                          border: Border.all(),
                          borderRadius: BorderRadius.circular(12.0),
                        ),
                        child: ListTile(
                          onTap: () {
                            globals.taskToEdit = value[index];
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => TaskEditor2()),
                            ).then((_) {setState(() {});}); // Update widget on return.
                          },
                          title: Text('${value[index].name}'),
                          trailing: Text('${value[index].mentalLoad.toInt()}', style: TextStyle(fontSize: 18)),
                        ),
                      );
                    },
                  );
                },
              ),
          ),
          ElevatedButton(
              onPressed: () {
                // Create new Task
                globals.createTask = true;
                Task newTask = Task();
                globals.user0.addTask(newTask);
                globals.taskToEdit = newTask;
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => TaskEditor2()),
                ).then((_) {setState(() {}); globals.taskToEdit = null; globals.createTask = false;}); // Update widget on return.
              },
              child: Text('Add Task')),
        ],
      ),
    );
  }
}

// TaskEditor widget. Modifies globals.taskToEdit.

class TaskEditor2 extends StatefulWidget {
  const TaskEditor2({super.key});

  @override
  TaskEditor2State createState() {
    return TaskEditor2State();
  }
}

class TaskEditor2State extends State<TaskEditor2> {
  final _formKey = GlobalKey<FormState>();

  final nameC = TextEditingController(text: globals.taskToEdit!.name);
  final dueDateC = TextEditingController(text: dateFormatter.format(globals.taskToEdit!.dueDate!));
  final mentalLoadC = TextEditingController(text: globals.taskToEdit!.mentalLoad.toString());

  @override
  void dispose() {
    nameC.dispose();
    dueDateC.dispose();
    mentalLoadC.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Edit task',
          style: TextStyle(
            color: Colors.black, fontSize: 26, fontWeight: FontWeight.bold),
        ),
      ),
      body: Form(
        key: _formKey,
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: TextFormField(
                controller: nameC,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return "Please enter a name.";
                  } return null;
                },
                decoration: const InputDecoration(
                  labelText: 'Task name',
                  hintText: 'Task name',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: TextFormField(
                controller: mentalLoadC,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return "Please enter a number.";
                  } 
                  double? num = double.tryParse(value);
                  if (num == null) {
                    return "Not a number!";
                  }
                  return null;
                },
                decoration: const InputDecoration(
                  labelText: 'Mental load',
                  hintText: '1-100',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: TextFormField(
                controller: dueDateC,
                validator: (value) {
                  if (DateTime.tryParse(dueDateC.text) == null) {
                    return "Please enter a date.";
                  } return null;
                },
                decoration: const InputDecoration(
                  labelText: 'Due date',
                  hintText: 'YYYY-MM-DD',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      globals.taskToEdit!.name = nameC.text;
                      globals.taskToEdit!.dueDate = DateUtils.dateOnly(DateTime.parse(dueDateC.text));
                      globals.taskToEdit!.mentalLoad = double.parse(mentalLoadC.text);
                      Navigator.pop(context);
                    }
                  },
                  style: ButtonStyle(backgroundColor: WidgetStatePropertyAll<Color>(Colors.green)),
                  child: Text('Confirm Changes', style: TextStyle(color: Colors.white))
                  ),
                SizedBox(width: 10.0),
                ElevatedButton(
                  onPressed: () {
                    globals.user0.removeTask(globals.taskToEdit!);
                    globals.taskToEdit = null;
                    Navigator.pop(context);
                  },
                  style: ButtonStyle(backgroundColor: WidgetStatePropertyAll<Color>(Colors.red)),
                  child: Builder(builder: (context) {
                    if (globals.createTask == true) {
                      return Text('Cancel', style: TextStyle(color: Colors.white));
                    } else {
                      return Text('Delete', style: TextStyle(color: Colors.white),);
                    }
                  }
                  )
                ),
              ],
            ),
          if (globals.createTask == false)
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ElevatedButton(
                      onPressed: () {
                        globals.taskForHistory = globals.taskToEdit;
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => TaskHistory()),
                        ).then((_) {setState(() {}); globals.taskForHistory = null;});
                      },
                      child: Text('Task History')),
                    SizedBox(height:30),
                    Flexible(
                      child: Center(
                        child: CheckboxListTile(
                          controlAffinity: ListTileControlAffinity.leading,
                          title: Text('Task Complete'),
                          value: globals.taskToEdit!.finished,
                          onChanged: (bool? value) {
                            setState(() {
                              globals.taskToEdit!.finished = value;
                              if (value == true) {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (context) => MLEvaluation()),
                              ).then((_) {setState(() {});}); 
                              }

                            });
                          } 
                        
                        ),
                      ),
                    ),
                    /* Padding(
                      padding: const EdgeInsets.only(top: 40.0),
                      child: ElevatedButton(
                        onPressed: () {
                          globals.user0.finishTask(globals.taskToEdit!);
                          globals.taskToEdit = null;
                          Navigator.pop(context);
                        },
                        style: ButtonStyle(backgroundColor: WidgetStatePropertyAll<Color>(Colors.green)),
                        child: Text('Completed Task', style: TextStyle(color: Colors.white),),
                      ),
                    ), */
                  ],
                ),
          ],
        )
      ),
    );
  }
}

// MLLimiteditor Widget. Works like TaskEditor. Modifies globals.limitToEdit.

class MLLimitEditor extends StatefulWidget {
  const MLLimitEditor({super.key});

  @override
  MLLimitEditorState createState() {
    return MLLimitEditorState();
  }
}

class MLLimitEditorState extends State<MLLimitEditor> {
  final _formKey = GlobalKey<FormState>();

  final limitC = TextEditingController(text: globals.user0.getMentalLoadLimit(globals.limitToEdit!).toString());


  @override
  void dispose() {
    limitC.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Edit Limit',
          style: TextStyle(
            color: Colors.black, fontSize: 26, fontWeight: FontWeight.bold),
        ),
      ),
      body: Form(
        key: _formKey,
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: TextFormField(
                controller: limitC,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return "Please enter a number.";
                  } 
                  double? num = double.tryParse(value);
                  if (num == null) {
                    return "Not a number!";
                  }
                  return null;
                },
                decoration: const InputDecoration(
                  labelText: 'Mental load limit',
                  hintText: '1-100',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      globals.user0.mentalLoadLimits[globals.limitToEdit!] = double.parse(limitC.text);
                      Navigator.pop(context);
                    }
                  },
                  child: Text('Done')
                  ),
              ],
            )
          ],
        )
      ),
    );
  }
}

class MLEvaluation extends StatefulWidget {

  const MLEvaluation({
  super.key,
  });

  @override
  State<MLEvaluation> createState() => _MLEvaluationState();
}

class _MLEvaluationState extends State<MLEvaluation> {
  final _formKey = GlobalKey<FormState>();

  final MLC = TextEditingController();


  @override
  void dispose() {
    MLC.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {


    globals.taskForHistory = globals.taskToEdit;

    List<Task> filteredTasks = [];
    for (Task task in globals.user0.tasks.values.where((t) =>
    (t.name == globals.taskForHistory!.name
    && t.dueDate!.isBefore(DateTime.now()))
    )) {
      filteredTasks.add(task);
    }

    
    filteredTasks = filteredTasks..sort((a,b) => a.toString().compareTo(b.toString()));
    // sorted in order from oldest to newest.



    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text(
          'Load Evaluation',
          style: TextStyle(
            color: Colors.black, fontSize: 26, fontWeight: FontWeight.bold),
        ),
      ),
      body: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Card(
            color: globals.taskForHistory!.color,
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text("Task History: ${globals.taskForHistory!.name}", style: TextStyle(fontSize: 20)),
            ),
          ),
          TaskHistoryWidget(),
          Form(
            key: _formKey,
            child: Column(
              children: <Widget>[
                Text('On average, you you gave this assigned a mental load of ${movingAverage(filteredTasks, 5).toInt()} recently.'),
                Text('How much Mental Load (1-100) did you get this time?'),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: TextFormField(
                    controller: MLC,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return "Please enter a number.";
                      } 
                      double? num = double.tryParse(value);
                      if (num == null) {
                        return "Not a number!";
                      }
                      return null;
                    },
                    decoration: const InputDecoration(
                      labelText: 'Mental load',
                      hintText: '1-100',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ElevatedButton(
                      onPressed: () {
                        if (_formKey.currentState!.validate()) {
                          globals.taskToEdit!.mentalLoad = double.parse(MLC.text);
                          Navigator.pop(context);
                        }
                      },
                      child: Text('Done')
                      ),
                  ],
                )
              ],
            )
          ),
        ],
      ),
    );
  }
}

// Task History uses globals.taskForHistory

class TaskHistory extends StatefulWidget {
  @override
  State<TaskHistory> createState() => _TaskHistoryState();
}

class _TaskHistoryState extends State<TaskHistory> {
  @override
  Widget build(BuildContext context) {


    return Scaffold(
      appBar: AppBar(
        title: Text('Task History', style: TextStyle(color: Colors.black, fontSize: 26, fontWeight: FontWeight.bold)),
      ),
      body: Column(
        children: [
          SizedBox(height: 20),
          Card(
            color: globals.taskForHistory!.color,
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text("Task: ${globals.taskForHistory!.name}", style: TextStyle(fontSize: 20)),
            ),
          ),
          SizedBox(height:15),
          TaskHistoryWidget(),
        ],
      )
    );
  }
}

class TaskHistoryWidget extends StatelessWidget {
  const TaskHistoryWidget({
    super.key,
  });

  @override
  Widget build(BuildContext context) {

    var displayRange = 5;

    // Filter and sort the tasks based on the selected task and its due date
    List<Task> getFilteredTasks() {
      List<Task> filteredTasks = [];
      for (Task task in globals.user0.tasks.values.where((t) =>
          (t.name == globals.taskForHistory!.name &&
              t.dueDate!.isBefore(DateTime.now())))) {
        filteredTasks.add(task);
      }

      filteredTasks.sort((a, b) => a.toString().compareTo(b.toString()));
      // sorted in order from oldest to newest.
      return filteredTasks;
    }

    // Generate the spots (data points) for the chart based on the tasks
    List<LineChartBarData> _getLineBarsData() {
      DateTime end = DateTime.now();
      DateTime start = end.add(Duration(days: -displayRange));

      List<Task> filteredTasks = getFilteredTasks();

      List<FlSpot> spots = [];
      for (var t = filteredTasks.length - 1;
          t >= max(0, filteredTasks.length - displayRange);
          t--) {
        spots.add(FlSpot((-filteredTasks.length + t + 1).toDouble(),
            filteredTasks[t].mentalLoad));
      }

      return [
        LineChartBarData(spots: spots, color: globals.taskForHistory!.color)
      ];
    }

    // Build the legend items
    Widget buildLegend() {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 20.0, horizontal: 30.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Legend for the current task (you can add more items if needed)
            Row(
              children: [
                Container(
                  width: 20,
                  height: 20,
                  color: globals.taskForHistory!.color, // Line color
                ),
                SizedBox(width: 5),
                Text(
                  "Mental Load of task during last completions", // Name of the task or other label
                  style: TextStyle(fontSize: 16),
                ),
              ],
            ),
            // You can add more rows here for additional lines
          ],
        ),
      );
    }

    return Padding(
      padding: EdgeInsets.only(top: 30.0, left: 30, right: 30, bottom: 5),
      child: Column(
        children: [
          // Line chart itself
          AspectRatio(
            aspectRatio: 2.0,
            child: LineChart(
              LineChartData(
                minY: 0,
                lineBarsData: _getLineBarsData(),
                gridData: FlGridData(
                  show: true,
                  horizontalInterval: 5,
                  verticalInterval: 1,
                ),
                titlesData: FlTitlesData(
                  show: true,
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 38,
                      interval: 1,
                      getTitlesWidget: (value, meta) {
                        String text = value.toInt().toString();
                        return SideTitleWidget(
                            child: Text(text), axisSide: meta.axisSide);
                      },
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 30, // Ensure there is enough space
                      interval: 5, // Adjust interval based on your data
                      getTitlesWidget: (value, meta) {
                        return Text(
                          value.toInt().toString(),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        );
                      },
                    ),
                  ),
                ),
                extraLinesData: ExtraLinesData(
                  horizontalLines: [
                    HorizontalLine(
                      y: movingAverage(getFilteredTasks(), 5),
                      dashArray: [6, 3],
                      color: const Color.fromARGB(255, 23, 4, 68),
                    )
                  ],
                ),
              ),
            ),
          ),

          // Add the legend below the chart
          buildLegend(),
        ],
      ),
    );
  }
}


class ReducedCalendar extends StatelessWidget {

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.calendar_today,
          size: 60,
          color: Colors.blue,
        ),
        Card(
          color:Colors.lightBlue,
          child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Text(
            "Tasks Today: ${globals.user0.getNumTasks(DateTime.now())}"
          ),
        )),
      ],
    );

    /* return Scaffold(
      body: AspectRatio(
        aspectRatio: 1.3,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text("Adv"),
          ],
        ),
      ),
    ); */
  }
}
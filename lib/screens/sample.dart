import "dart:convert";
import 'package:http/http.dart' as http;
import "package:flutter/material.dart";

class SamplePage extends StatefulWidget {
  const SamplePage(
      {super.key,
      required this.menuScreenContext,
      required this.onScreenHideButtonPressed,
      this.hideStatus = false});
  final BuildContext menuScreenContext;
  final VoidCallback onScreenHideButtonPressed;
  final bool hideStatus;

  @override
  State<SamplePage> createState() => _SamplePageState();
}

class _SamplePageState extends State<SamplePage> {
  List<dynamic> data = [];
  Future<void> loadData() async {
    final response = await http.get(
        Uri.parse('https://venue-d65fd-default-rtdb.firebaseio.com/.json'));
    if (response.statusCode == 200) {
      data = json.decode(response.body);
      setState(() {
        data = data;
      });
      return json.decode(response.body);
    } else {
      throw Exception('Failed to load data');
    }
  }

  @override
  void initState() {
    super.initState();
    loadData();
    //database!.deleteAllEmployee();
    //.then((value) => catalogdata=value);
  }

  @override
  Widget build(BuildContext context) {
    // final height = MediaQuery.of(context).size.height;
    final width = MediaQuery.of(context).size.width;

    /*   for (int i = 0; i < data.length; i++) {
      database!.saveEmployee(
        EmployeeCompanion(
          name: d.Value(data[i]["title"].toString()),
        ),
      );
    }  */
    return Container(
      width: width,
      /*  child: FutureBuilder<List<EmployeeData>>(
        future: database?.getEmployee(),
        builder: (context, s) {
          if (s.hasData) {
            if (s.data!.isNotEmpty) {
              List<EmployeeData>? data = s.data;
              return Center(
                child: Column(
                  children: data!.map((e) => Text(textScaler: const TextScaler.linear(1.0),e.name!)).toList(),
                ),
              );
            } else {
              return const Center(
                child: Text(textScaler: const TextScaler.linear(1.0),"No data available"),
              );
            }
          }
          return Container();
        },
      ), */
    );
    //MyApp();
  }
}

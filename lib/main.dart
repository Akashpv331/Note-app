import 'package:flutter/material.dart';
import 'package:note_app/ui/home.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  ThemeMode _themeMode=ThemeMode.light;


  Future<void> _loadThemePreference()async{
SharedPreferences pre= await SharedPreferences.getInstance();
bool isDarkMode=pre.getBool("isDark")??false;
setState(() {
  _themeMode =isDarkMode?ThemeMode.dark:ThemeMode.light;
});


  }


  Future<void> _toggleTheme(bool isDarkMode)async{
SharedPreferences pre= await SharedPreferences.getInstance();

setState(() {
  _themeMode =isDarkMode?ThemeMode.dark:ThemeMode.light;
  pre.setBool("isDark", isDarkMode);
});}
@override
  void initState() {
    // TODO: implement initState
    super.initState();
    _loadThemePreference();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Note App',
      theme: ThemeData(
       
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,brightness: Brightness.light
      ),darkTheme: ThemeData(brightness: Brightness.dark),themeMode: _themeMode,
      
      home: Home(onThemeChanged:_toggleTheme ,),
    
    );
  }
}


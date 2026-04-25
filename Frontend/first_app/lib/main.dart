import 'package:flutter/material.dart';
import 'dart:convert';
import 'dart:math' as math;
import 'package:http/http.dart' as http;

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true, fontFamily: 'SF Pro Display'),
      home: NexusMatchScreen(),
    );
  }
}

class NexusMatchScreen extends StatefulWidget {
  @override
  _NexusMatchScreenState createState() => _NexusMatchScreenState();
}

class _NexusMatchScreenState extends State<NexusMatchScreen> {
  final TextEditingController needController = TextEditingController();
  List<Map<String, TextEditingController>> volunteers = [];
  List<dynamic> results = [];
  bool isAnalyzing = false;

  void addVolunteer() {
    setState(() {
      volunteers.add({
        "name": TextEditingController(),
        "skill": TextEditingController(),
        "project": TextEditingController(),
        "rating": TextEditingController(),
      });
    });
  }

  void analyze() async {
    setState(() => isAnalyzing = true);

    try {
      // 🔹 Convert volunteers into JSON format
      List<Map<String, dynamic>> volunteerList = volunteers.map((v) {
        return {
          "name": v["name"]!.text,
          "skill": v["skill"]!.text,
          "past_project": v["project"]!.text,
          "rating": double.tryParse(v["rating"]!.text) ?? 0,
        };
      }).toList();

      // 🔹 Create request body
      var body = jsonEncode({
        "need": needController.text,
        "volunteers": volunteerList,
      });

      // 🔹 Send POST request to Flask
      var response = await http.post(
        Uri.parse("https://vivekrajput-dev-volunteer-ai.hf.space/predict"), // 👈 IMPORTANT
        headers: {"Content-Type": "application/json"},
        body: body,
      );

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);

        setState(() {
          results = data["matches"];
        });
      } else {
        print("Server Error: ${response.body}");
      }
    } catch (e) {
      print("Error: $e");
    }

    setState(() => isAnalyzing = false);
  }

  Widget getBadge(int index) {
    List<String> badges = [
      "🥇 1st Place",
      "🥈 2nd Place",
      "🥉 3rd Place",
      "🏅 Top Performer",
    ];
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Colors.amber.shade400, Colors.orange.shade400],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.amber.shade200.withOpacity(0.3),
            blurRadius: 8,
            spreadRadius: 0,
          ),
        ],
      ),
      child: Text(
        badges[index.clamp(0, badges.length - 1)],
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(-0.5, -0.8),
            colors: [
              Color(0xFF0C1425),
              Color(0xFF1A233A),
              Color(0xFF243B55),
              Color(0xFF2C3E50),
            ],
            stops: [0.0, 0.3, 0.7, 1.0],
          ),
        ),
        child: SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: EdgeInsets.all(24),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    // ✨ Premium Header
                    Hero(
                      tag: "nexus_title",
                      child: Row(
                        children: [
                          Container(
                            padding: EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
                              ),
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Color(0xFF6366F1).withOpacity(0.4),
                                  blurRadius: 20,
                                  spreadRadius: 0,
                                ),
                              ],
                            ),
                            child: Icon(
                              Icons.insights,
                              color: Colors.white,
                              size: 24,
                            ),
                          ),
                          SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "NexusMatch",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 32,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.5,
                                    shadows: [
                                      Shadow(
                                        color: Colors.black26,
                                        offset: Offset(0, 2),
                                        blurRadius: 4,
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  "AI-Powered Volunteer Intelligence",
                                  style: TextStyle(
                                    color: Colors.white70,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 40),

                    // 🎯 Organization Need
                    NeoContainer(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Organization Need",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(height: 16),
                          NeoTextField(
                            controller: needController,
                            hintText: "Describe your urgent need...",
                            prefixIcon: Icons.help_outline,
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 24),

                    // ➕ Add Volunteers
                    NeoButton(
                      onPressed: volunteers.length < 5 ? addVolunteer : null,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.person_add, size: 20),
                          SizedBox(width: 8),
                          Text(
                            volunteers.length < 5
                                ? "+ Add Volunteer"
                                : "Max 5 Volunteers",
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 24),

                    // 👥 Volunteers List
                    Text(
                      "Volunteers (${volunteers.length})",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    SizedBox(height: 16),
                  ]),
                ),
              ),
              SliverToBoxAdapter(
                child: Column(
                  children: volunteers.asMap().entries.map((entry) {
                    int index = entry.key;
                    return Padding(
                      padding: EdgeInsets.only(bottom: 16),
                      child: NeoContainer(
                        child: VolunteerCard(
                          index: index,
                          controllers: entry.value,
                          onDelete: () {
                            setState(() {
                              volunteers.removeAt(index);
                            });
                          },
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              SliverPadding(
                padding: EdgeInsets.fromLTRB(24, 24, 24, 100),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    // 🚀 Analyze Button
                    NeoButton.gradient(
                      onPressed: volunteers.isNotEmpty && !isAnalyzing
                          ? analyze
                          : null,
                      child: isAnalyzing
                          ? Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.white,
                                    ),
                                  ),
                                ),
                                SizedBox(width: 12),
                                Text("Analyzing..."),
                              ],
                            )
                          : Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.analytics, size: 20),
                                SizedBox(width: 8),
                                Text("Analyze & Rank"),
                              ],
                            ),
                    ),
                    SizedBox(height: 32),

                    // 🏆 Results Section
                    if (results.isNotEmpty) ...[
                      Text(
                        "Top Matches (${results.length})",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(height: 16),
                      ...results.asMap().entries.map((entry) {
                        int index = entry.key;
                        var result = entry.value;
                        return Padding(
                          padding: EdgeInsets.only(bottom: 16),
                          child: NeoContainer(
                            child: ResultCard(
                              data: result,
                              badge: getBadge(index),
                              rank: index + 1,
                            ),
                          ),
                        );
                      }).toList(),
                    ],
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// 🌟 Neo Container - Premium Glass Effect
class NeoContainer extends StatelessWidget {
  final Widget child;
  final double? width;
  final EdgeInsets? margin;

  const NeoContainer({Key? key, required this.child, this.width, this.margin})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      margin: margin,
      padding: EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withOpacity(0.08),
            Colors.white.withOpacity(0.05),
            Colors.black.withOpacity(0.2),
          ],
          stops: [0.0, 0.5, 1.0],
        ),
        border: Border.all(color: Colors.white.withOpacity(0.1), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 20,
            offset: Offset(0, 10),
          ),
          BoxShadow(
            color: Colors.white.withOpacity(0.05),
            blurRadius: 10,
            spreadRadius: -5,
          ),
        ],
      ),
      child: child,
    );
  }
}

// ✨ Neo Text Field
class NeoTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final IconData? prefixIcon;
  final bool obscureText;
  final TextInputType? keyboardType;

  const NeoTextField({
    Key? key,
    required this.controller,
    required this.hintText,
    this.prefixIcon,
    this.obscureText = false,
    this.keyboardType,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      style: TextStyle(
        color: Colors.white,
        fontSize: 16,
        fontWeight: FontWeight.w500,
      ),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: TextStyle(color: Colors.white60, fontSize: 16),
        prefixIcon: prefixIcon != null
            ? Icon(prefixIcon, color: Colors.white60)
            : null,
        filled: true,
        fillColor: Colors.white.withOpacity(0.08),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: Colors.white.withOpacity(0.2),
            width: 1,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(
            color: Colors.white.withOpacity(0.2),
            width: 1,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: Color(0xFF6366F1), width: 2),
        ),
        contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      ),
    );
  }
}

// 🚀 Neo Button
class NeoButton extends StatelessWidget {
  final VoidCallback? onPressed;
  final Widget child;
  final bool isGradient;

  NeoButton({
    Key? key,
    required this.onPressed,
    required this.child,
    this.isGradient = false,
  }) : super(key: key);

  NeoButton.gradient({
    Key? key,
    required VoidCallback? onPressed,
    required Widget child,
  }) : this(key: key, onPressed: onPressed, child: child, isGradient: true);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 32, vertical: 18),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: isGradient
              ? LinearGradient(
                  colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
          color: isGradient ? null : Colors.white.withOpacity(0.15),
          border: Border.all(color: Colors.white.withOpacity(0.2), width: 1),
          boxShadow: [
            BoxShadow(
              color: (isGradient ? Color(0xFF6366F1) : Colors.white)
                  .withOpacity(0.3),
              blurRadius: 15,
              spreadRadius: 0,
            ),
          ],
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [child]),
      ),
    );
  }
}

// 👤 Volunteer Card
class VolunteerCard extends StatelessWidget {
  final int index;
  final Map<String, TextEditingController> controllers;
  final VoidCallback onDelete;

  const VolunteerCard({
    Key? key,
    required this.index,
    required this.controllers,
    required this.onDelete,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: EdgeInsets.all(12),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF10B981), Color(0xFF059669)],
            ),
            shape: BoxShape.circle,
          ),
          child: Text(
            "${index + 1}",
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
        ),
        SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: NeoTextField(
                      controller: controllers["name"]!,
                      hintText: "Volunteer Name",
                    ),
                  ),
                  SizedBox(width: 12),
                  IconButton(
                    onPressed: onDelete,
                    icon: Icon(Icons.close, color: Colors.white60),
                    padding: EdgeInsets.all(8),
                    constraints: BoxConstraints(),
                  ),
                ],
              ),
              SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: NeoTextField(
                      controller: controllers["skill"]!,
                      hintText: "Skill/Expertise",
                      prefixIcon: Icons.work_outline,
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: NeoTextField(
                      controller: controllers["rating"]!,
                      hintText: "Rating (1-5)",
                      prefixIcon: Icons.star_outline,
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16),
              NeoTextField(
                controller: controllers["project"]!,
                hintText: "Past Project Experience",
                prefixIcon: Icons.history,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// 🏆 Result Card
class ResultCard extends StatelessWidget {
  final dynamic data;
  final Widget badge;
  final int rank;

  const ResultCard({
    Key? key,
    required this.data,
    required this.badge,
    required this.rank,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    double score = data["match_score"] * 100;
    Color scoreColor = score > 70
        ? Colors.green
        : score > 40
        ? Colors.orange
        : Colors.redAccent;

    return Row(
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
            ),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Color(0xFF6366F1).withOpacity(0.4),
                blurRadius: 15,
              ),
            ],
          ),
          child: Center(
            child: Text(
              "$rank",
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 24,
              ),
            ),
          ),
        ),
        SizedBox(width: 20),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      data["name"],
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  badge,
                ],
              ),
              SizedBox(height: 12),
              Text(
                data["skill"],
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: 8),
              Text(
                data["past_project"],
                style: TextStyle(color: Colors.white54, fontSize: 14),
              ),
              SizedBox(height: 16),
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          scoreColor.withOpacity(0.2),
                          Colors.transparent,
                        ],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: scoreColor.withOpacity(0.3)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.bar_chart, size: 16, color: scoreColor),
                        SizedBox(width: 4),
                        Text(
                          "${score.toStringAsFixed(1)}%",
                          style: TextStyle(
                            color: scoreColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 16),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.star, color: Colors.amber, size: 18),
                      SizedBox(width: 4),
                      Text(
                        "${data["rating"]}",
                        style: TextStyle(
                          color: Colors.amber,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

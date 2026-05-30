import 'dart:convert';
import 'package:flutter/material.dart';
import 'api/api_service.dart';
import 'model/result.dart';

class HomeScreen extends StatefulWidget {
  final int userId;
  final String fullName;

  HomeScreen({required this.userId, required this.fullName});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Result> _results = []; 
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchResults();
  }

  void _fetchResults() async {
    try {
      final response = await ApiService.getResults(widget.userId);
      if (response.statusCode == 200) {
        final List<dynamic> parsedJson = jsonDecode(response.body);
        setState(() {
          _results = parsedJson.map((json) => Result.fromJson(json)).toList();
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  double _calculateGPA() {
    if (_results.isEmpty) return 0.0;
    double total = 0.0;
    for (var item in _results) {
      total += (item.processScore * 0.3 + item.examScore * 0.7);
    }
    return double.parse((total / _results.length).toStringAsFixed(2));
  }

  @override
  Widget build(BuildContext context) {
    final double gpa = _calculateGPA();

    return Scaffold(
      backgroundColor: Color(0xFFF8FAFC),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        title: Text(
          "Cổng Học Tập",
          style: TextStyle(color: Color(0xFF1E293B), fontWeight: FontWeight.w900, fontSize: 22),
        ),
        actions: [
          Container(
            margin: EdgeInsets.only(right: 16, top: 8, bottom: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: Colors.black, blurRadius: 4, offset: Offset(0, 2))],
            ),
            child: IconButton(
              icon: Icon(Icons.logout_rounded, color: Colors.redAccent, size: 20),
              onPressed: () => Navigator.pushReplacementNamed(context, '/login'),
            ),
          )
        ],
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF4F46E5))))
          : Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 10),
                  
                  // --- BANNER PROFILE GRADIENT HOÀNG GIA ---
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFF4F46E5), Color(0xFF6366F1)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(color: Color(0xFF4F46E5).withOpacity(0.3), blurRadius: 15, offset: Offset(0, 8))
                      ],
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(20.0),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Container(
                                decoration: BoxDecoration(
                                  border: Border.all(color: Colors.white24, width: 3),
                                  shape: BoxShape.circle,
                                ),
                                child: CircleAvatar(
                                  radius: 26,
                                  backgroundColor: Colors.white.withOpacity(0.2),
                                  child: Icon(Icons.school_rounded, size: 28, color: Colors.white),
                                ),
                              ),
                              SizedBox(width: 15),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      widget.fullName,
                                      style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 0.5),
                                    ),
                                    SizedBox(height: 4),
                                    Text(
                                      "Mã số sinh viên: ${widget.userId}",
                                      style: TextStyle(color: Colors.white.withOpacity(0.75), fontSize: 13, fontWeight: FontWeight.w500),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 16),
                          Divider(color: Colors.white24, height: 1),
                          SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _buildStatItem("Điểm tích lũy", "$gpa", Icons.star_rounded),
                              _buildStatItem("Môn đã học", "${_results.length}", Icons.menu_book_rounded),
                            ],
                          )
                        ],
                      ),
                    ),
                  ),
                  
                  SizedBox(height: 25),
                  Text(
                    "Danh sách bảng điểm chi tiết",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF334155)),
                  ),
                  SizedBox(height: 12),
                  
                  Expanded(
                    child: _results.isEmpty
                        ? Center(child: Text("Chưa có dữ liệu điểm học tập.", style: TextStyle(color: Colors.grey)))
                        : ListView.builder(
                            physics: BouncingScrollPhysics(),
                            itemCount: _results.length,
                            itemBuilder: (context, index) {
                              final item = _results[index];
                              final Map<String, dynamic> gradeStyle = _getGradeStyle(item.finalGrade);
                              
                              return Container(
                                margin: EdgeInsets.only(bottom: 12),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  boxShadow: [
                                    BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: Offset(0, 4))
                                  ],
                                ),
                                child: Padding(
                                  padding: EdgeInsets.all(16.0),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 48,
                                        height: 48,
                                        decoration: BoxDecoration(
                                          color: gradeStyle['bg'],
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: Center(
                                          child: Text(
                                            item.finalGrade.isEmpty ? '-' : item.finalGrade.toUpperCase(),
                                            style: TextStyle(color: gradeStyle['text'], fontSize: 18, fontWeight: FontWeight.w900),
                                          ),
                                        ),
                                      ),
                                      SizedBox(width: 14),
                                      
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              item.subjectName,
                                              style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            SizedBox(height: 4),
                                            Text(
                                              "Mã môn: ${item.subjectCode}",
                                              style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                                            ),
                                            SizedBox(height: 8),
                                            Row(
                                              children: [
                                                _buildScoreTag("Quá trình", "${item.processScore}"),
                                                SizedBox(width: 10),
                                                _buildScoreTag("Thi cuối kỳ", "${item.examScore}"),
                                              ],
                                            )
                                          ],
                                        ),
                                      ),
                                      
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.end,
                                        children: [
                                          Container(
                                            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                            decoration: BoxDecoration(
                                              color: Color(0xFFF1F5F9),
                                              borderRadius: BorderRadius.circular(20),
                                            ),
                                            child: Text(
                                              item.semester,
                                              style: TextStyle(fontSize: 10, color: Color(0xFF475569), fontWeight: FontWeight.bold),
                                            ),
                                          ),
                                          SizedBox(height: 6),
                                          Text(
                                            item.academicYear,
                                            style: TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
                                          )
                                        ],
                                      )
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: Colors.white70, size: 18),
        SizedBox(width: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: TextStyle(color: Colors.white60, fontSize: 11)),
            Text(value, style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold)),
          ],
        )
      ],
    );
  }

  Widget _buildScoreTag(String label, String score) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: Color(0xFFF8FAFC), borderRadius: BorderRadius.circular(6)),
      child: RichText(
        text: TextSpan(
          style: TextStyle(fontSize: 11, color: Color(0xFF475569)),
          children: [
            TextSpan(text: "$label: "),
            TextSpan(text: score, style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
          ],
        ),
      ),
    );
  }

  Map<String, dynamic> _getGradeStyle(String grade) {
    switch (grade.toUpperCase().trim()) {
      case 'A': return {'bg': Color(0xFFDCFCE7), 'text': Color(0xFF15803D)};
      case 'B': return {'bg': Color(0xFFDBEAFE), 'text': Color(0xFF1D4ED8)};
      case 'C': return {'bg': Color(0xFFFEF9C3), 'text': Color(0xFFA16207)};
      case 'D': return {'bg': Color(0xFFFFEDD5), 'text': Color(0xFFC2410C)};
      case 'F': return {'bg': Color(0xFFFEE2E2), 'text': Color(0xFFB91C1C)};
      default: return {'bg': Color(0xFFF1F5F9), 'text': Color(0xFF64748B)};
    }
  }
}
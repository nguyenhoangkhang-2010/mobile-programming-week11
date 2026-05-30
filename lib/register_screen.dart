import 'package:flutter/material.dart';
import 'api/api_service.dart';

class RegisterScreen extends StatefulWidget {
  @override
  _RegisterScreenState createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameCtrl = TextEditingController();
  final _usernameCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _confirmPasswordCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  bool _obscurePass = true;
  bool _isLoading = false;

  void _register() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      Map<String, dynamic> regData = {
        "FullName": _fullNameCtrl.text.trim(),
        "Username": _usernameCtrl.text.trim(),
        "Password": _passwordCtrl.text.trim(),
        "PhoneNumber": _phoneCtrl.text.trim(),
        "Address": _addressCtrl.text.trim(),
        "Email": _emailCtrl.text.trim(),
        "DateOfBirth": DateTime.now().toIso8601String(),
      };

      try {
        final response = await ApiService.register(regData);
        if (response.statusCode == 200) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Đăng ký thành công!"), backgroundColor: Colors.green)
          );
          Navigator.pop(context);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Tài khoản hoặc email đã tồn tại!"), backgroundColor: Colors.redAccent)
          );
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Lỗi kết nối máy chủ"), backgroundColor: Colors.redAccent)
        );
      } finally {
        setState(() => _isLoading = false);
      }
    }
  }

  InputDecoration _inputStyle(String label, IconData icon, {Widget? suffix}) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: Color(0xFF64748B), size: 22),
      suffixIcon: suffix,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: Color(0xFFE2E8F0)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: Color(0xFF4F46E5), width: 2),
      ),
      filled: true,
      fillColor: Colors.white,
      contentPadding: EdgeInsets.symmetric(vertical: 14),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF8FAFC),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFF1E293B), size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text("Tạo Tài Khoản", style: TextStyle(color: Color(0xFF1E293B), fontWeight: FontWeight.bold)),
      ),
      body: SingleChildScrollView(
        physics: BouncingScrollPhysics(),
        padding: EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                "Đăng ký thông tin học viên mới",
                style: TextStyle(fontSize: 14, color: Color(0xFF64748B)),
              ),
              SizedBox(height: 25),
              TextFormField(controller: _fullNameCtrl, decoration: _inputStyle("Họ và tên", Icons.badge_outlined), validator: (v) => v!.isEmpty ? "Không được để trống" : null),
              SizedBox(height: 16),
              TextFormField(controller: _usernameCtrl, decoration: _inputStyle("Tên đăng nhập", Icons.person_outline_rounded), validator: (v) => v!.isEmpty ? "Không được để trống" : null),
              SizedBox(height: 16),
              TextFormField(
                controller: _emailCtrl, 
                decoration: _inputStyle("Email sinh viên", Icons.email_outlined),
                validator: (v) {
                  if (v!.isEmpty) return "Không được để trống";
                  if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(v)) return "Email không hợp lệ";
                  return null;
                },
              ),
              SizedBox(height: 16),
              TextFormField(
                controller: _phoneCtrl, 
                decoration: _inputStyle("Số điện thoại", Icons.phone_android_outlined),
                validator: (v) => v!.isEmpty || v.length < 10 ? "Số điện thoại không hợp lệ" : null,
              ),
              SizedBox(height: 16),
              TextFormField(controller: _addressCtrl, decoration: _inputStyle("Địa chỉ hiện tại", Icons.map_outlined), validator: (v) => v!.isEmpty ? "Không được để trống" : null),
              SizedBox(height: 16),
              TextFormField(
                controller: _passwordCtrl, 
                obscureText: _obscurePass,
                decoration: _inputStyle("Mật khẩu", Icons.lock_outline_rounded, suffix: IconButton(
                  icon: Icon(_obscurePass ? Icons.visibility_off_outlined : Icons.visibility_outlined, color: Color(0xFF64748B)),
                  onPressed: () => setState(() => _obscurePass = !_obscurePass),
                )),
                validator: (v) {
                  if (v!.isEmpty) return "Không được để trống";
                  if (!RegExp(r'^(?=.*[A-Za-z])(?=.*\d)(?=.*[@$!%*#?&])[A-Za-z\d@$!%*#?&]{6,}$').hasMatch(v)) {
                    return "Yêu cầu từ 6 ký tự gồm chữ, số và ký tự đặc biệt";
                  }
                  return null;
                },
              ),
              SizedBox(height: 16),
              TextFormField(
                controller: _confirmPasswordCtrl, 
                obscureText: _obscurePass,
                decoration: _inputStyle("Xác nhận mật khẩu", Icons.lock_reset_rounded),
                validator: (v) => v != _passwordCtrl.text ? "Mật khẩu xác nhận không trùng khớp" : null,
              ),
              SizedBox(height: 30),
              
              _isLoading
                  ? Center(child: CircularProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF4F46E5))))
                  : Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: [Color(0xFF4F46E5), Color(0xFF6366F1)]),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(color: Color(0xFF4F46E5).withOpacity(0.25), blurRadius: 12, offset: Offset(0, 4))
                        ],
                      ),
                      child: ElevatedButton(
                        onPressed: _register,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          padding: EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        child: Text("Đăng Ký Khóa Học", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
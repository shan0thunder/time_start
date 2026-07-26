/// 输入验证工具类
class Validators {
  Validators._();

  /// 验证邮箱
  static String? email(String? value) {
    if (value == null || value.isEmpty) {
      return '请输入邮箱地址';
    }
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value)) {
      return '请输入有效的邮箱地址';
    }
    return null;
  }

  /// 验证密码
  static String? password(String? value) {
    if (value == null || value.isEmpty) {
      return '请输入密码';
    }
    if (value.length < 6) {
      return '密码至少需要 6 个字符';
    }
    return null;
  }

  /// 验证非空
  static String? required(String? value, [String fieldName = '此字段']) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName不能为空';
    }
    return null;
  }

  /// 验证手机号（中国大陆）
  static String? phone(String? value) {
    if (value == null || value.isEmpty) {
      return '请输入手机号';
    }
    final phoneRegex = RegExp(r'^1[3-9]\d{9}$');
    if (!phoneRegex.hasMatch(value)) {
      return '请输入有效的手机号';
    }
    return null;
  }

  /// 验证数字
  static String? number(String? value) {
    if (value == null || value.isEmpty) {
      return '请输入数字';
    }
    if (double.tryParse(value) == null) {
      return '请输入有效的数字';
    }
    return null;
  }

  /// 验证长度
  static String? length(String? value, int min, int max) {
    if (value == null || value.isEmpty) {
      return '请输入内容';
    }
    if (value.length < min) {
      return '至少需要 $min 个字符';
    }
    if (value.length > max) {
      return '不能超过 $max 个字符';
    }
    return null;
  }
}

abstract class PiiMasker {
  static String maskPhone(String? phone) {
    if (phone == null || phone.trim().isEmpty) return '';
    final cleaned = phone.trim();
    if (cleaned.length < 10) return cleaned;
    
    final prefix = cleaned.length > 10 ? cleaned.substring(0, cleaned.length - 10) : '';
    final number = cleaned.substring(cleaned.length - 10);
    
    final masked = '${number.substring(0, 2)}*****${number.substring(7)}';
    return prefix.isEmpty ? masked : '$prefix $masked';
  }

  static String maskNationalId(String? id) {
    if (id == null || id.trim().isEmpty) return '';
    final cleaned = id.trim().replaceAll('-', '').replaceAll(' ', '');
    if (cleaned.length < 4) return cleaned;
    final lastFour = cleaned.substring(cleaned.length - 4);
    return 'XXXX-XXXX-$lastFour';
  }

  static String maskEmail(String? email) {
    if (email == null || !email.contains('@')) return email ?? '';
    final parts = email.split('@');
    final name = parts[0];
    final domain = parts[1];
    if (name.length <= 2) return '${name[0]}*@$domain';
    return '${name[0]}***${name[name.length - 1]}@$domain';
  }
}

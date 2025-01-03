

class Validators {
  static String? validatePhoneNumber(String? value) {
    if (value == null) {
      return "Please Enter Number";
    } else if (value.isEmpty) {
      return "Please Enter Number";
    } else if (value.length > 10 || value.length < 10) {
      return "Please Enter 10 Digit Number";
    }
  }


  static bool isValidEmail(String email) {
    // Regular expression for basic email validation
    final RegExp emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    return emailRegex.hasMatch(email);
  }

  static String? validateEmail(String? value) {
    // Name validation
    if (value == null || value.isEmpty) {
      return 'Please enter your Email';
    } else if (isValidEmail(value) == false) {
      return 'Please enter valid Email';
    }
    return null;
  }

 

  static String? validateName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your name';
    }
    return null;
  }

}

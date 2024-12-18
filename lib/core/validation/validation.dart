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

  static String? validatePincode(String? value) {
    // Name validation
    if (value == null || value.isEmpty) {
      return 'Please enter your pincode';
    }
    return null;
  }

  static String? validateName(String? value) {
    // Name validation
    if (value == null || value.isEmpty) {
      return 'Please enter your name';
    }
    return null;
  }
  static String? validatePromoCode(String? value) {
    // Name validation
    if (value == null || value.isEmpty) {
      return 'Please enter promocode';
    }
    return null;
  }
 
  static String? validateState(String? value) {
    // Name validation
    if (value == null || value.isEmpty) {
      return 'Please enter state name';
    }
    return null;
  }

  static String? validateCountry(String? value) {
    // Name validation
    if (value == null || value.isEmpty) {
      return 'Please enter country name';
    }
    return null;
  }
  static String? validateCity(String? value) {
    // Name validation
    if (value == null || value.isEmpty) {
      return 'Please enter city name';
    }
    return null;
  }

  static String? validateTime(String? value) {
    // Name validation
    if (value == null || value.isEmpty) {
      return 'Please Choose Time';
    }
    return null;
  }

  static String? validateWorkingDays(String? value) {
    // Name validation
    if (value == null || value.isEmpty || value == '0') {
      return 'Please select Working Days';
    }
    return null;
  }
}

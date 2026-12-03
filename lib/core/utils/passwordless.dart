import 'dart:convert';

/// The design has no password field, but the API needs one for login and signup.
/// The app derives a stable password from the email so the user never types it.
String derivedPassword(String email) =>
    base64Url.encode(utf8.encode('crafty-bay:${email.trim().toLowerCase()}'));

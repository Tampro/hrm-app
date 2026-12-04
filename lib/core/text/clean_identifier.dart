final _invisible = RegExp('[\u0000-\u001F\u007F​-‍⁠﻿]');

/// A username or email as the user meant it: without the invisible control and
/// zero-width characters a paste can carry (a trailing NUL made Keycloak answer
/// "user not found"), and trimmed. `String.trim()` alone keeps those characters.
/// Not for passwords: they are sent exactly as typed.
String cleanIdentifier(String value) => value.replaceAll(_invisible, '').trim();

import 'dart:io';

/// On mobile and desktop, a lost or refused connection is a [SocketException].
bool isSocketError(Object error) => error is SocketException;

import 'dart:convert';
import 'dart:io';

Future<String> readTextFile(String path) async =>
    utf8.decode(await File(path).readAsBytes(), allowMalformed: true);

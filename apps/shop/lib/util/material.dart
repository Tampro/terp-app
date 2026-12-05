// GetX (get 4.7.x) is built on package:flutter/material.dart. Flutter 3.50 moved
// Material to package:material_ui, a separate copy whose types (ThemeData,
// MaterialApp…) do not match GetX's. Until GetX moves, the whole app uses the
// framework copy through this one re-export.
// ignore: deprecated_member_use
export 'package:flutter/material.dart';

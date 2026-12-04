import 'package:flutter/material.dart';

// Existing customer home page colors, shared by cart and checkout.
const Color cartBeige = Color(0xFFFBF4F1);
const Color cartDarkPurple = Color(0xFF493653);
const Color cartAubergine = Color(0xFF5E2750);

const String kCurrency = 'MAD';

String formatPrice(double value) => '${value.toStringAsFixed(2)} $kCurrency';

import 'package:flutter/material.dart';
import '../models/transaction.dart';

class AppConstants {
  static const List<Category> expenseCategories = [
    Category(
      id: 'food',
      name: 'Food',
      icon: Icons.restaurant,
      color: Colors.orange,
    ),
    Category(
      id: 'transport',
      name: 'Transport',
      icon: Icons.directions_bus,
      color: Colors.blue,
    ),
    Category(
      id: 'rent',
      name: 'Rent',
      icon: Icons.home,
      color: Colors.purple,
    ),
    Category(
      id: 'shopping',
      name: 'Shopping',
      icon: Icons.shopping_bag,
      color: Colors.pink,
    ),
    Category(
      id: 'health',
      name: 'Health',
      icon: Icons.medical_services,
      color: Colors.red,
    ),
    Category(
      id: 'education',
      name: 'Education',
      icon: Icons.school,
      color: Colors.indigo,
    ),
    Category(
      id: 'entertainment',
      name: 'Entertainment',
      icon: Icons.movie,
      color: Colors.amber,
    ),
    Category(
      id: 'others',
      name: 'Others',
      icon: Icons.more_horiz,
      color: Colors.grey,
    ),
  ];

  static const List<Category> incomeCategories = [
    Category(
      id: 'salary',
      name: 'Salary',
      icon: Icons.attach_money,
      color: Colors.green,
    ),
    Category(
      id: 'business',
      name: 'Business',
      icon: Icons.business_center,
      color: Colors.blueGrey,
    ),
    Category(
      id: 'freelance',
      name: 'Freelance',
      icon: Icons.laptop_mac,
      color: Colors.teal,
    ),
    Category(
      id: 'investment',
      name: 'Investment',
      icon: Icons.trending_up,
      color: Colors.indigo,
    ),
    Category(
      id: 'gift',
      name: 'Gift',
      icon: Icons.card_giftcard,
      color: Colors.pinkAccent,
    ),
    Category(
      id: 'other_income',
      name: 'Other',
      icon: Icons.attach_money, // Or another suitable icon
      color: Colors.grey,
    ),
  ];

  static List<Category> get allCategories => [...expenseCategories, ...incomeCategories];

  static const List<Map<String, String>> currencies = [
    {'name': 'India', 'symbol': '₹', 'code': 'INR'},
    {'name': 'USA', 'symbol': '\$', 'code': 'USD'},
    {'name': 'UK', 'symbol': '£', 'code': 'GBP'},
    {'name': 'Europe', 'symbol': '€', 'code': 'EUR'},
    {'name': 'Japan', 'symbol': '¥', 'code': 'JPY'},
    {'name': 'Australia', 'symbol': 'A\$', 'code': 'AUD'},
    {'name': 'Canada', 'symbol': 'C\$', 'code': 'CAD'},
    {'name': 'Singapore', 'symbol': 'S\$', 'code': 'SGD'},
    {'name': 'UAE', 'symbol': 'د.إ', 'code': 'AED'},
    {'name': 'Switzerland', 'symbol': 'CHF', 'code': 'CHF'},
    {'name': 'China', 'symbol': '¥', 'code': 'CNY'},
    {'name': 'Hong Kong', 'symbol': 'HK\$', 'code': 'HKD'},
    {'name': 'South Korea', 'symbol': '₩', 'code': 'KRW'},
    {'name': 'Brazil', 'symbol': 'R\$', 'code': 'BRL'},
    {'name': 'Mexico', 'symbol': 'MX\$', 'code': 'MXN'},
    {'name': 'Russia', 'symbol': '₽', 'code': 'RUB'},
    {'name': 'South Africa', 'symbol': 'R', 'code': 'ZAR'},
    {'name': 'Thailand', 'symbol': '฿', 'code': 'THB'},
    {'name': 'Malaysia', 'symbol': 'RM', 'code': 'MYR'},
    {'name': 'Indonesia', 'symbol': 'Rp', 'code': 'IDR'},
    {'name': 'Philippines', 'symbol': '₱', 'code': 'PHP'},
    {'name': 'Vietnam', 'symbol': '₫', 'code': 'VND'},
    {'name': 'Turkey', 'symbol': '₺', 'code': 'TRY'},
    {'name': 'Saudi Arabia', 'symbol': '﷼', 'code': 'SAR'},
    {'name': 'Nigeria', 'symbol': '₦', 'code': 'NGN'},
    {'name': 'Egypt', 'symbol': 'E£', 'code': 'EGP'},
    {'name': 'Pakistan', 'symbol': '₨', 'code': 'PKR'},
    {'name': 'Bangladesh', 'symbol': '৳', 'code': 'BDT'},
    {'name': 'New Zealand', 'symbol': 'NZ\$', 'code': 'NZD'},
    {'name': 'Sweden', 'symbol': 'kr', 'code': 'SEK'},
    {'name': 'Norway', 'symbol': 'kr', 'code': 'NOK'},
    {'name': 'Denmark', 'symbol': 'kr', 'code': 'DKK'},
    {'name': 'Poland', 'symbol': 'zł', 'code': 'PLN'},
    {'name': 'Israel', 'symbol': '₪', 'code': 'ILS'},
    {'name': 'Argentina', 'symbol': 'AR\$', 'code': 'ARS'},
  ];
}

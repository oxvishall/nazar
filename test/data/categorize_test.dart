import 'package:flutter_test/flutter_test.dart';
import 'package:nazar/data/categorize.dart';
import 'package:nazar/data/models/category.dart';

void main() {
  test('merchants from bank SMS', () {
    expect(guessCategory('SWIGGY'), Category.food);
    expect(guessCategory('swiggy instamart'), Category.groceries);
    expect(guessCategory('zomato@hdfcbank'), Category.food);
    expect(guessCategory('AMAZON PAY INDIA'), Category.shopping);
    expect(guessCategory('Sri Kauvery Medical'), Category.health);
    expect(guessCategory('RAZORPAY_NETFLIX'), Category.bills);
    expect(guessCategory('KUMAR GENERAL STORE'), Category.groceries);
    expect(guessCategory('INDIAN OIL CORP'), Category.fuel);
  });

  test('Quick add words, including Hinglish', () {
    expect(guessCategory('doodh'), Category.groceries);
    expect(guessCategory('petrol'), Category.fuel);
    expect(guessCategory('auto'), Category.travel);
  });

  test('unknown falls back to Other', () {
    expect(guessCategory('MEENA R K'), Category.other);
  });

  test('short brands only match whole words', () {
    expect(guessCategory('COCA COLA AGENCY'), Category.other);
    expect(guessCategory('PUBLIC TRUST'), Category.other);
    expect(guessCategory('Current account fee'), Category.other);
    expect(guessCategory('OLA CABS'), Category.travel);
  });
}

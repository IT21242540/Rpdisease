// ignore_for_file: use_key_in_widget_constructors

import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:rpskindisease/mixin/responsive-layout-mixin.dart';

class CustomCarouselSlider extends StatelessWidget with ResponsiveLayoutMixin {
  /// When set, the carousel uses this height (e.g. when embedded in HomeScreen).
  final double? height;

  CustomCarouselSlider({Key? key, this.height}) : super(key: key);

  final List<String> imageList = [
    'assets/images/slider 1.jpeg',
    'assets/images/slider 2.jpeg',
    'assets/images/slider 3.jpeg',
    'assets/images/slider 4.jpeg',
  ];
  @override
  Widget build(BuildContext context) {
    final double carouselHeight = height ?? getScreenHeight(context);
    return SizedBox(
      height: carouselHeight,
      width: double.infinity,
      child: CarouselSlider(
        options: CarouselOptions(
          autoPlay: true,
          enlargeCenterPage: true,
          enlargeFactor: 0.14,
          height: carouselHeight,
          aspectRatio: 16 / 9,
          autoPlayInterval: const Duration(seconds: 4),
          autoPlayAnimationDuration: const Duration(milliseconds: 720),
          viewportFraction: 0.9,
          padEnds: true,
        ),
        items: imageList.map((imageUrl) {
          return Builder(
            builder: (BuildContext context) {
              final scheme = Theme.of(context).colorScheme;
              return Container(
                width: MediaQuery.of(context).size.width,
                margin: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.06),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                  image: DecorationImage(
                    image: AssetImage(imageUrl),
                    fit: BoxFit.cover,
                  ),
                ),
              );
            },
          );
        }).toList(),
      ),
    );
  }
}

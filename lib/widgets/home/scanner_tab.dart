import 'package:flutter/material.dart';
import '../../main.dart';
import '../../theme/wave_header.dart';
import 'lecture_tab.dart';

class ScannerTab extends StatelessWidget {
  const ScannerTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackgroundLight,
      body: Column(
        children: [
          const WaveHeader(
            height: 140,
            child: SafeArea(
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: Text(
                  'Scanner une facture',
                  style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ),
          Expanded(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 300,
                    height: 400,
                    decoration: BoxDecoration(
                      color: Colors.black,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: kCrimson, width: 2),
                    ),
                    child: Stack(
                      children: [
                        const Center(
                          child: Icon(Icons.camera_alt, color: Colors.white54, size: 48),
                        ),
                        // Viewfinder corners
                        Positioned(top: 20, left: 20, child: _buildCorner(top: true, left: true)),
                        Positioned(top: 20, right: 20, child: _buildCorner(top: true, left: false)),
                        Positioned(bottom: 20, left: 20, child: _buildCorner(top: false, left: true)),
                        Positioned(bottom: 20, right: 20, child: _buildCorner(top: false, left: false)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                  const Text(
                    'Placez la facture dans le cadre',
                    style: TextStyle(color: kTextDark, fontSize: 16),
                  ),
                  const SizedBox(height: 32),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton(
                        onPressed: () {},
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: kTextDark,
                          shape: const CircleBorder(),
                          padding: const EdgeInsets.all(16),
                        ),
                        child: const Icon(Icons.photo_library),
                      ),
                      const SizedBox(width: 24),
                      ElevatedButton(
                        onPressed: () {
                          // Stub pour simuler un scan
                          Navigator.push(context, MaterialPageRoute(builder: (_) => const LectureTab()));
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: kCrimson,
                          shape: const CircleBorder(),
                          padding: const EdgeInsets.all(24),
                        ),
                        child: const Icon(Icons.camera, size: 32, color: Colors.white),
                      ),
                      const SizedBox(width: 24),
                      ElevatedButton(
                        onPressed: () {},
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: kTextDark,
                          shape: const CircleBorder(),
                          padding: const EdgeInsets.all(16),
                        ),
                        child: const Icon(Icons.flash_on),
                      ),
                    ],
                  )
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCorner({required bool top, required bool left}) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        border: Border(
          top: top ? const BorderSide(color: kCrimson, width: 4) : BorderSide.none,
          bottom: !top ? const BorderSide(color: kCrimson, width: 4) : BorderSide.none,
          left: left ? const BorderSide(color: kCrimson, width: 4) : BorderSide.none,
          right: !left ? const BorderSide(color: kCrimson, width: 4) : BorderSide.none,
        ),
      ),
    );
  }
}

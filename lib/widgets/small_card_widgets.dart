import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';

/// All sizes inside the card are measured from the design (306 wide).
/// FittedBox scales the whole card to the available width.
class SmallCard extends StatelessWidget {
  static const double _designWidth = 306;

  // Sampled from the design. Use these for `color`.
  static const Color eventsColor = Color(0xFFEBF8FD);
  static const Color financeColor = Color(0xFFF5F2FE);
  static const Color transportColor = Color(0xFFEBF9F5);
  static const Color newsColor = Color(0xFFFDEBF7);

  final String title;
  final String subtitle;
  final String icon;
  final Color color; 
  final VoidCallback onTap;
  final double designHeight; 

  const SmallCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
    this.designHeight = 148,
  });

  // Whatever colour is passed in, only a design tint is ever painted.
  Color get _tint {
    final hue = HSLColor.fromColor(color).hue;
    if (hue >= 60 && hue < 180) return transportColor; // greens, teals
    if (hue >= 180 && hue < 230) return eventsColor; // blues
    if (hue >= 230 && hue < 300) return financeColor; // purples
    return newsColor; // pinks, reds
  }

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: _designWidth / designHeight,
      child: FittedBox(
        child: SizedBox(
          width: _designWidth,
          height: designHeight,
          child: _card(),
        ),
      ),
    );
  }

  Widget _card() {
    final radius = BorderRadius.circular(52);

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            blurRadius: 24,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.white,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Stack(
            children: [
              // Pastel curved shape on the right
              Positioned(
                left: 218,
                top: 2,
                right: 2,
                bottom: 2,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: _tint,
                    borderRadius: const BorderRadius.horizontal(
                      left: Radius.elliptical(62, 72),
                      right: Radius.circular(50),
                    ),
                  ),
                ),
              ),

              // White panel behind the illustration
              Positioned(
                left: 170,
                top: (designHeight - 86) / 2,
                width: 104,
                height: 86,
                child: const DecoratedBox(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.horizontal(
                      right: Radius.circular(24),
                    ),
                  ),
                ),
              ),

              // Illustration
              Positioned(
                left: 156,
                top: (designHeight - 90) / 2,
                width: 130,
                height: 90,
                child: icon.toLowerCase().endsWith('.svg')
                    ? SvgPicture.asset(icon, fit: BoxFit.contain)
                    : Image.asset(icon, fit: BoxFit.contain),
              ),

              // Title and subtitle
              Positioned(
                left: 32,
                top: 0,
                bottom: 0,
                width: 150,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 2,
                      textScaler: TextScaler.noScaling,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 27,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF0F172A),
                        height: 1.22,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      maxLines: 2,
                      textScaler: TextScaler.noScaling,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 20,

                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF64748B),
                        height: 1.12, 
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The 2 x 2 grid from the design. Change the asset paths to yours.
class SmallCardGrid extends StatelessWidget {
  const SmallCardGrid({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: SmallCard(
                  title: 'Events',
                 
                  subtitle: 'Go to \n Calander',
                  icon: 'assets/icons/events.svg',
                  color: SmallCard.eventsColor,
                  onTap: () {},
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SmallCard(
                  title: 'Finance',
                  subtitle: 'Check Your\nBills',
                  icon: 'assets/icons/finance.svg',
                  color: SmallCard.financeColor,
                  onTap: () {},
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: SmallCard(
                  title: 'Transpor\ntation',
                  subtitle: 'Track Your Bus',
                  icon: 'assets/icons/transport.svg',
                  color: SmallCard.transportColor,
                  designHeight: 165,
                  onTap: () {},
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SmallCard(
                  title: 'News &\nNotice',
                  subtitle: 'Go to News',
                  icon: 'assets/icons/news.svg',
                  color: SmallCard.newsColor,
                  designHeight: 165,
                  onTap: () {},
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
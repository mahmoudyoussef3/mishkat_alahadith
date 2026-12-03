import 'package:flutter/widgets.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:mishkat_almasabih/features/about_us/presentation/ui/widgets/build_social_icon.dart';

class SocialIconsRow extends StatelessWidget {
  const SocialIconsRow({super.key});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 12.w,
      runSpacing: 12.h,
      children: [
        BuildSocialIcon(
          icon: FontAwesomeIcons.whatsapp,
          label: 'واتساب',
          url: 'https://whatsapp.com/channel/0029VazdI4N84OmAWA8h4S2F',
        ),
        BuildSocialIcon(
          icon: FontAwesomeIcons.instagram,
          label: 'إنستغرام',
          url: 'https://www.instagram.com/mishkahcom1',
        ),
        BuildSocialIcon(
          url: 'https://x.com/mishkahcom1',
          icon: FontAwesomeIcons.twitter,
          label: 'إكس',
        ),
        BuildSocialIcon(
          icon: FontAwesomeIcons.facebook,
          label: 'فيسبوك',
          url: 'https://facebook.com/mishkahcom1',
        ),
        BuildSocialIcon(
          icon: FontAwesomeIcons.envelope,
          label: 'البريد الإلكتروني',
          url: 'mailto:Meshkah@hadith-shareef.com',
        ),
      ],
    );
  }
}

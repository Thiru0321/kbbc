import 'package:wtlc/app_imports.dart';
import '../new_ui/theme/app_colors.dart';

// ignore: must_be_immutable
class Wallet extends StatefulWidget {
  List<dynamic> data;

  Wallet({
    Key? key,
    required this.data,
  }) : super(key: key);

  @override
  State<Wallet> createState() => _WalletState();
}

class _WalletState extends State<Wallet> {
  late List walletData;

  @override
  void initState() {
    super.initState();
    walletData = widget.data;
  }

  int selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return walletData.isEmpty
        ? const SizedBox()
        : Padding(
            padding: EdgeInsets.symmetric(horizontal: 4.w),
            child: Column(
              children: walletData.map<Widget>((item) {
                return Container(
                  margin: EdgeInsets.only(bottom: 4.h),
                  padding:
                      EdgeInsets.symmetric(vertical: 6.h, horizontal: 10.w),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.4),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      // Icon container with theme logo fallback
                      Container(
                        width: 24.w,
                        height: 24.w,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.primary.withValues(alpha: 0.2),
                          border: Border.all(
                            color: AppColors.primary.withValues(alpha: 0.5),
                            width: 1,
                          ),
                        ),
                        child: ClipOval(
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              // Theme logo as background fallback
                              Padding(
                                padding: EdgeInsets.all(4.w),
                                child: Image.asset(
                                  AppColors.logoPath ??
                                      AppColors.splashLogoPath ??
                                      AppColors.defaultLogoPath,
                                  fit: BoxFit.contain,
                                  errorBuilder: (context, error, stackTrace) =>
                                      Icon(
                                    Icons.wallet,
                                    color: AppColors.primary,
                                    size: 12.w,
                                  ),
                                ),
                              ),
                              // Network image on top if URL is valid
                              if (item['URL'] != null &&
                                  item['URL'].toString().isNotEmpty &&
                                  (item['URL']
                                          .toString()
                                          .startsWith('http://') ||
                                      item['URL']
                                          .toString()
                                          .startsWith('https://')))
                                Image.network(
                                  item['URL'],
                                  width: 14.w,
                                  height: 14.w,
                                  fit: BoxFit.contain,
                                  errorBuilder: (context, error, stackTrace) =>
                                      const SizedBox.shrink(),
                                ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(width: 10.w),
                      // Text - Title
                      Expanded(
                        child: Text(
                          item["Cap"] ?? "Balance",
                          textScaler: const TextScaler.linear(1.0),
                          style: TextStyle(
                            fontFamily: Constant.fontFamily,
                            fontSize: 12.sp,
                            color: const Color(0xFF1A1A2E),
                            fontVariations: const [FontVariation('wght', 500)],
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      // Value
                      Text(
                        item["Bal"]?.toString() ??
                            "0", // Convert to string (handles both int and String)
                        textScaler: const TextScaler.linear(1.0),
                        style: TextStyle(
                          fontFamily: Constant.fontFamily,
                          fontSize: 13.sp,
                          color: const Color(0xFF1A1A2E),
                          fontVariations: const [FontVariation('wght', 700)],
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          );
  }
}

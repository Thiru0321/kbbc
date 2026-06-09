import 'package:wtlc/app_imports.dart';
import 'package:wtlc/command_call.dart';
import '../new_ui/theme/app_colors.dart';

class PointTransfer extends StatefulWidget {
  const PointTransfer(
      {super.key,
      required this.imgUrl,
      required this.title,
      required this.poinBalance,
      required this.name,
      required this.memberID,
      required this.min,
      required this.max,
      required this.pointBalanceText,
      required this.cardBalanceText});
  final String imgUrl;
  final String title;
  final String poinBalance;
  final String name;
  final String memberID;
  final int min;
  final int max;
  final String pointBalanceText;
  final String cardBalanceText;
  @override
  // ignore: library_private_types_in_public_api
  _PointTransferState createState() => _PointTransferState();
}

class _PointTransferState extends State<PointTransfer> {
  TextEditingController? textEditingController;
  var _value = '';
  var mainTitle = ['1', '2', '3', '4', '5', '6', '7', '8', '9', 'B', '0', 'OK'];
  // var subTitle = ["", "", "", "", "", "", "", "", "", null, "", null];

  @override
  void initState() {
    textEditingController =
        TextEditingController(text: 'Enter Transfer Amount');

    super.initState();
  }

  bool isEnableOk = false;

  void _setText(String value) {
    String updatedValue = '$_value$value';
    var intValue = int.tryParse(updatedValue);

    if (intValue != null && intValue <= widget.max) {
      setState(() {
        _value = updatedValue;
        if (intValue >= widget.min) {
          isEnableOk = true;
        }
      });
      textEditingController!.text = '\$$_value';
    }
  }

  void _clear() {
    if (_value.isNotEmpty) {
      setState(() {
        _value = _value.substring(0, _value.length - 1);
        textEditingController!.text = '\$$_value';
        if (_value.isEmpty) {
          setState(() {
            isEnableOk = false;
            textEditingController!.text = 'Enter Transfer Amount';
          });
        }
      });
    }
  }

  List<Widget> _getDialerButtons() {
    var rows = <Widget>[];
    var items = <Widget>[];

    for (var i = 0; i < mainTitle.length; i++) {
      if (i % 3 == 0 && i > 0) {
        rows.add(Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: items));
        rows.add(SizedBox(
          height: 6.h,
        ));
        items = <Widget>[];
      }
      items.add(mainTitle[i] == 'B'
          ? DialButton(
              iconColor: _value.isNotEmpty ? ThemeColors.white : Colors.white,
              icon: Icons.backspace,
              color: ThemeColors.primaryColor,
              onPressed: () {
                _clear();
              })
          : mainTitle[i] == 'OK'
              ? DialButton(
                  textColor: isEnableOk ? ThemeColors.white : Colors.white,
                  color: isEnableOk ? ThemeColors.primaryColor : Colors.white24,
                  title: 'OK',
                  onPressed: () async {
                    if (isEnableOk) {
                      Map<String, dynamic> inputData = {
                        'amount': _value,
                        "purpose": "GSLAPI"
                      };
                      PopUpWidgets.showonlyLoadingDialog(context);
                      var data = await CommandCall.get407requestdata(inputData);
                      if (!mounted) return;
                      safePop(context, rootNavigator: true);
                      if (data["errorCode"] == '0') {
                        _value.isNotEmpty ? safePop(context) : null;
                        String errorMessage =
                            await Common.messageTable.getMessagesByCode('1205');
                        if (!mounted) return;
                        PopUpWidgets.pointsTransferSuccess(context,
                            points: _value,
                            memberID: widget.memberID,
                            name: widget.name,
                            successMsg: errorMessage);
                      }
                    }
                  },
                )
              : DialButton(
                  title: mainTitle[i],
                  color: ThemeColors.primaryColor,
                  textColor: const Color.fromARGB(255, 255, 255, 255),
                  onPressed: () {
                    _setText(mainTitle[i]);
                  }));
    }
    //To Do: Fix this workaround for last row
    rows.add(
        Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: items));
    rows.add(SizedBox(
      height: 6.h,
    ));

    return rows;
  }

  /// Check if URL is valid for image loading
  bool _isValidImageUrl(String? url) {
    return url != null &&
        url.isNotEmpty &&
        url != 'null' &&
        (url.startsWith('http://') || url.startsWith('https://'));
  }

  /// Build header image with theme logo fallback
  Widget _buildHeaderImage() {
    if (_isValidImageUrl(widget.imgUrl)) {
      return FadeInImage(
        placeholder: AssetImage(
          AppColors.logoPath ??
              AppColors.splashLogoPath ??
              AppColors.defaultLogoPath,
        ),
        image: NetworkImage(widget.imgUrl),
        imageErrorBuilder: (context, error, stackTrace) {
          return _buildLogoFallback();
        },
        fit: BoxFit.fitHeight,
      );
    }
    return _buildLogoFallback();
  }

  /// Build theme logo fallback
  Widget _buildLogoFallback() {
    return Container(
      color: AppColors.surfaceVariant,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Center(
        child: Image.asset(
          AppColors.logoPath ??
              AppColors.splashLogoPath ??
              AppColors.defaultLogoPath,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stackTrace) => Icon(
            Icons.card_giftcard,
            size: 24,
            color: AppColors.primary,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    var screenSize = MediaQuery.of(context).size;
    // ignore: unused_element
    sizeFactor(value) => screenSize.height * (value);
    debugPrint(widget.imgUrl);
    return Material(
      color: Colors.white,
      child: Center(
        child: Column(
          children: <Widget>[
            Padding(
              padding: EdgeInsets.only(top: 0.w, bottom: 15.w),
              child: Container(
                decoration: BoxDecoration(
                    color: ThemeColors.primaryColor,
                    borderRadius:
                        BorderRadius.only(topLeft: Radius.circular(12))),
                height: 30.w,
                width: double.infinity,
                child: Center(
                  child: Text(' ${widget.title}',
                      textScaler: const TextScaler.linear(1.0),
                      style: TextStyle(
                          fontFamily: Constant.fontFamily,
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w700,
                          color: ThemeColors.white)),
                ),
                // child: _buildHeaderImage(),
              ),
            ),
            Padding(
              padding: EdgeInsets.only(
                left: 10.w,
                right: 10.w,
                bottom: 0,
              ),
              child: Text(
                widget.name,
                textScaler: const TextScaler.linear(1.0),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: Constant.fontFamily,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w700,
                  // color: ThemeColors.white,
                ),
                maxLines: 2,
              ),
            ),
            Padding(
              padding: EdgeInsets.only(
                top: 4.w,
                left: 10.w,
                right: 10.w,
                bottom: 5.w,
              ),
              child: Text(
                'Membership #${widget.memberID}',
                textScaler: const TextScaler.linear(1.0),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: Constant.fontFamily,
                  fontSize: 14.sp,
                  fontStyle: FontStyle.normal,
                  fontWeight: FontWeight.w600,
                  color: ThemeColors.black,
                ),
                maxLines: 2,
              ),
            ),
            Padding(
              padding: EdgeInsets.only(
                top: 4.w,
                left: 10.w,
                right: 10.w,
                bottom: 10.w,
              ),
              child: Text(
                '${widget.pointBalanceText}: \$${widget.poinBalance}',
                textScaler: const TextScaler.linear(1.0),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: Constant.fontFamily,
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: ThemeColors.black,
                ),
                maxLines: 2,
              ),
            ),
            Stack(
              alignment: Alignment.center,
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.w),
                  child: Container(
                    height: 50,
                    width: double.infinity,
                    decoration: BoxDecoration(
                        color: ThemeColors.primaryColor,
                        borderRadius:
                            const BorderRadius.all(Radius.circular(40))),
                  ),
                ),
                Padding(
                  padding:
                      EdgeInsets.only(left: 20.w, right: 20.w, bottom: 3.w),
                  // ignore: sized_box_for_whitespace
                  child: SizedBox(
                    height: 44.w,
                    child: Center(
                      child: TextFormField(
                        // scrollPhysics: NeverScrollableScrollPhysics(),
                        enabled: false,
                        decoration: InputDecoration(
                          floatingLabelAlignment: FloatingLabelAlignment.center,
                          contentPadding:
                              const EdgeInsets.symmetric(horizontal: 10),
                          filled: false,
                          fillColor: ThemeColors.primaryColor,
                          border: InputBorder.none,
                          // hintStyle: TextStyle(
                          //   fontFamily: Constant.fontFamily,
                          //   fontSize: 12.sp,
                          //   color: const Color.fromARGB(124, 0, 0, 0),
                          // ),
                          // hintText: 'Enter Transfer Amount',
                          // alignLabelWithHint: true,
                        ),
                        style: TextStyle(
                          fontFamily: Constant.fontFamily,
                          color: textEditingController!.text !=
                                  'Enter Transfer Amount'
                              ? ThemeColors.white
                              : ThemeColors.white,
                          fontSize: textEditingController!.text !=
                                  'Enter Transfer Amount'
                              ? 18.sp
                              : 12.sp,
                          fontWeight: FontWeight.w700,
                        ),
                        textAlign: TextAlign.center,
                        controller: textEditingController,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: EdgeInsets.only(
                top: 0,
                left: 10.w,
                right: 10.w,
                bottom: 4.w,
              ),
              child: Text(
                '(Minimum amount \$${widget.min} / Maximum amount \$${widget.max})',
                textScaler: const TextScaler.linear(1.0),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: Constant.fontFamily,
                  fontSize: 10.sp,
                  fontWeight: FontWeight.w600,
                  color: ThemeColors.black,
                ),
                maxLines: 2,
              ),
            ),
            Padding(
              padding: EdgeInsets.only(
                top: 4.w,
                left: 10.w,
                right: 10.w,
                bottom: 20.w,
              ),
              child: Text(
                '${widget.cardBalanceText}: \$--',
                textScaler: const TextScaler.linear(1.0),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: Constant.fontFamily,
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w700,
                  color: ThemeColors.black,
                ),
                maxLines: 2,
              ),
            ),
            Padding(
              padding: EdgeInsets.only(left: 35.w, right: 35.w, bottom: 10.w),
              child: Column(
                children: [
                  ..._getDialerButtons(),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}

class DialButton extends StatefulWidget {
  // ignore: overridden_fields
  @override
  // ignore: overridden_fields
  final Key? key;
  final String? title;
  final Color? color;
  final Color? textColor;
  final IconData? icon;
  final Color? iconColor;
  final VoidCallback onPressed; // Specify the exact function signature
  const DialButton(
      {this.key,
      this.title,
      this.color,
      this.textColor,
      this.icon,
      this.iconColor,
      required this.onPressed});

  @override
  // ignore: library_private_types_in_public_api
  _DialButtonState createState() => _DialButtonState();
}

class _DialButtonState extends State<DialButton>
    with SingleTickerProviderStateMixin {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 50.w,
      width: 50.w,
      child: ElevatedButton(
          style: ButtonStyle(
            backgroundColor: WidgetStatePropertyAll(widget.color),
            shape: const WidgetStatePropertyAll(CircleBorder()),
            padding: const WidgetStatePropertyAll(EdgeInsets.all(0)),
            overlayColor: WidgetStateProperty.all<Color>(
              const Color.fromARGB(26, 255, 255, 255),
            ),
          ),
          onPressed: widget.onPressed,
          child: ClipOval(
            child: Center(
                child: widget.icon == null
                    ? Text(
                        widget.title!,
                        textScaler: const TextScaler.linear(1.0),
                        style: TextStyle(
                            fontFamily: Constant.fontFamily,
                            fontSize:
                                widget.title == "OK" && widget.icon == null
                                    ? 19.sp
                                    : 26.sp,
                            color: widget.textColor,
                            fontWeight:
                                widget.title == "OK" && widget.icon == null
                                    ? FontWeight.w700
                                    : FontWeight.w700),
                      )
                    : Icon(widget.icon, size: 20.w, color: widget.iconColor)),
          )),
    );
  }
}

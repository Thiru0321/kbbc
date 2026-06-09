import 'package:equatable/equatable.dart';

class ProfileItems extends Equatable {
  final String? profileHeader;
  final String? membershipheader;
  final String? membershipname;
  final String? membertier;
  final String? memberPhoto;
  final String? memberid;
  final String? phno;
  final String? mailid;
  final String? membershiprenew;
  final String? membervalid;
  final double? fontsizes;
  final double? membertxtsiz;
  final double? memheader;
  final String? qrData;
  final String? smsOptIn;
  final String? emailOptIn;
  final String? marketingOptIn;
  final String? gamingSMS;
  final String? gamingEmail;

  const ProfileItems({
    this.profileHeader,
    this.memberPhoto,
    this.membershipheader,
    this.membertier,
    this.memberid,
    this.phno,
    this.mailid,
    this.membershiprenew,
    this.membershipname,
    this.membervalid,
    this.fontsizes,
    this.membertxtsiz,
    this.memheader,
    this.qrData,
    this.smsOptIn,
    this.emailOptIn,
    this.marketingOptIn,
    this.gamingSMS,
    this.gamingEmail,
  });

  const ProfileItems.empty()
      : this(
            memberPhoto: null,
            profileHeader: null,
            membershipheader: null,
            membertier: null,
            memberid: null,
            phno: null,
            mailid: null,
            membershiprenew: null,
            membershipname: null,
            membervalid: null,
            fontsizes: null,
            membertxtsiz: null,
            memheader: null,
            qrData: null,
            smsOptIn: null,
            emailOptIn: null,
            gamingSMS: null,
            gamingEmail: null,
            marketingOptIn: null);

  @override
  List<Object?> get props => [
        memberPhoto,
        profileHeader,
        membershipheader,
        memberid,
        membertier,
        /* images */ membershiprenew,
        phno,
        mailid,
        membershipname,
        membervalid,
        fontsizes,
        membertxtsiz,
        memheader,
        qrData,
        smsOptIn,
        emailOptIn,
        gamingSMS,
        gamingEmail,
        marketingOptIn
      ];

  ProfileItems copyWith({
    String? profileHeader,
    String? membershipheader,
    String? membershipname,
    String? membertier,
    String? memberPhoto,
    String? memberid,
    String? phno,
    String? mailid,
    String? membershiprenew,
    String? membervalid,
    double? fontsizes,
    double? membertxtsiz,
    double? memheader,
    String? qrData,
    String? smsOptIn,
    String? emailOptIn,
    String? marketingOptIn,
    String? gamingSMS,
    String? gamingEmail,
  }) {
    return ProfileItems(
      profileHeader: profileHeader ?? this.profileHeader,
      memberPhoto: memberPhoto ?? this.memberPhoto,
      membershipheader: membershipheader ?? this.membershipheader,
      membertier: membertier ?? this.membertier,
      memberid: memberid ?? this.memberid,
      phno: phno ?? this.phno,
      mailid: mailid ?? this.mailid,
      membershiprenew: membershiprenew ?? this.membershiprenew,
      membershipname: membershipname ?? this.membershipname,
      membervalid: membervalid ?? this.membervalid,
      fontsizes: fontsizes ?? this.fontsizes,
      membertxtsiz: membertxtsiz ?? this.membertxtsiz,
      memheader: memheader ?? this.memheader,
      qrData: qrData ?? this.qrData,
      smsOptIn: smsOptIn ?? this.smsOptIn,
      emailOptIn: emailOptIn ?? this.emailOptIn,
      marketingOptIn: marketingOptIn ?? this.marketingOptIn,
      gamingSMS: gamingSMS ?? this.gamingSMS,
      gamingEmail: gamingEmail ?? this.gamingEmail,
    );
  }
}

class MembershipDetails extends Equatable {
  final String? memberName;

  final int? memberId;
  final String? memberQr;
  final String? memberValidDate;
  const MembershipDetails(
      {this.memberName, this.memberValidDate, this.memberId, this.memberQr});

  const MembershipDetails.empty()
      : this(
            memberName: null,
            memberValidDate: null,
            memberId: null,
            memberQr: null);

  @override
  List<Object?> get props => [memberName, memberValidDate, memberId, memberQr];
}

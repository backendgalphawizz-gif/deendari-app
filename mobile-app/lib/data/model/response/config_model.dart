class ConfigModel {
  bool? status;
  String? message;
  ConfigData? data;

  ConfigModel({this.status, this.message, this.data});

  ConfigModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    message = json['message'];
    data = json['data'] != null ? ConfigData.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = Map<String, dynamic>();
    data['status'] = this.status;
    data['message'] = this.message;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class ConfigData {
  GlobalSetting? globalSetting;
  List<String>? salutations;
  List<Teams>? teams;
  List<String>? genders;
  List<String>? maritalStatus;
  List<Designations>? designations;
  List<String>? skills;
  List<Countries>? countries;

  ConfigData(
      {this.globalSetting,
        this.salutations,
        this.teams,
        this.genders,
        this.maritalStatus,
        this.designations,
        this.skills,
        this.countries});

  ConfigData.fromJson(Map<String, dynamic> json) {
    globalSetting = json['global_setting'] != null
        ? new GlobalSetting.fromJson(json['global_setting'])
        : null;
    salutations = json['salutations'].cast<String>();
    if (json['teams'] != null) {
      teams = <Teams>[];
      json['teams'].forEach((v) {
        teams!.add(new Teams.fromJson(v));
      });
    }
    genders = json['genders'].cast<String>();
    maritalStatus = json['marital_status'].cast<String>();
    if (json['designations'] != null) {
      designations = <Designations>[];
      json['designations'].forEach((v) {
        designations!.add(new Designations.fromJson(v));
      });
    }
    skills = json['skills'].cast<String>();
    if (json['countries'] != null) {
      countries = <Countries>[];
      json['countries'].forEach((v) {
        countries!.add(new Countries.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.globalSetting != null) {
      data['global_setting'] = this.globalSetting!.toJson();
    }
    data['salutations'] = this.salutations;
    if (this.teams != null) {
      data['teams'] = this.teams!.map((v) => v.toJson()).toList();
    }
    data['genders'] = this.genders;
    data['marital_status'] = this.maritalStatus;
    if (this.designations != null) {
      data['designations'] = this.designations!.map((v) => v.toJson()).toList();
    }
    data['skills'] = this.skills;
    if (this.countries != null) {
      data['countries'] = this.countries!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class GlobalSetting {
  int? id;
  String? globalAppName;
  String? logo;
  String? lightLogo;
  dynamic loginBackground;
  String? logoBackgroundColor;
  String? headerColor;
  String? sidebarLogoStyle;
  String? locale;
  String? hash;
  String? purchaseCode;
  String? supportedUntil;
  dynamic purchasedOn;
  String? lastLicenseVerifiedAt;
  String? googleRecaptchaStatus;
  String? googleRecaptchaV2Status;
  dynamic googleRecaptchaV2SiteKey;
  dynamic googleRecaptchaV2SecretKey;
  String? googleRecaptchaV3Status;
  dynamic googleRecaptchaV3SiteKey;
  dynamic googleRecaptchaV3SecretKey;
  int? appDebug;
  dynamic currencyConverterKey;
  String? currencyKeyVersion;
  dynamic dedicatedSubdomain;
  String? momentFormat;
  String? timezone;
  int? rtl;
  String? licenseType;
  int? hideCronMessage;
  int? systemUpdate;
  int? showReviewModal;
  String? lastCronRun;
  String? favicon;
  String? authTheme;
  String? authThemeText;
  String? sessionDriver;
  String? allowedFileTypes;
  int? allowedFileSize;
  int? allowMaxNoOfFiles;
  int? datatableRowLimit;
  int? showUpdatePopup;
  dynamic termsLink;
  String? signUpTerms;
  String? googleCalendarStatus;
  dynamic googleClientId;
  dynamic googleClientSecret;
  String? googleCalendarVerificationStatus;
  dynamic googleId;
  dynamic name;
  dynamic token;
  String? companyEmail;
  dynamic companyPhone;
  dynamic address;
  dynamic website;
  int? currencyId;
  String? dateFormat;
  dynamic datePickerFormat;
  String? timeFormat;
  String? latitude;
  String? longitude;
  String? activeTheme;
  dynamic lastUpdatedBy;
  dynamic googleMapKey;
  int? roundedTheme;
  int? frontDesign;
  int? emailVerification;
  String? logoFront;
  int? loginUi;
  dynamic authCss;
  dynamic authCssThemeTwo;
  dynamic newCompanyLocale;
  int? frontendDisable;
  String? setupHomepage;
  dynamic customHomepageUrl;
  dynamic expiredMessage;
  int? enableRegister;
  int? registrationOpen;
  int? companyNeedApproval;
  String? email;
  String? logoUrl;
  dynamic loginBackgroundUrl;
  bool? showPublicMessage;
  String? momentDateFormat;
  String? faviconUrl;
  String? logoFrontUrl;

  GlobalSetting(
      {this.id,
        this.globalAppName,
        this.logo,
        this.lightLogo,
        this.loginBackground,
        this.logoBackgroundColor,
        this.headerColor,
        this.sidebarLogoStyle,
        this.locale,
        this.hash,
        this.purchaseCode,
        this.supportedUntil,
        this.purchasedOn,
        this.lastLicenseVerifiedAt,
        this.googleRecaptchaStatus,
        this.googleRecaptchaV2Status,
        this.googleRecaptchaV2SiteKey,
        this.googleRecaptchaV2SecretKey,
        this.googleRecaptchaV3Status,
        this.googleRecaptchaV3SiteKey,
        this.googleRecaptchaV3SecretKey,
        this.appDebug,
        this.currencyConverterKey,
        this.currencyKeyVersion,
        this.dedicatedSubdomain,
        this.momentFormat,
        this.timezone,
        this.rtl,
        this.licenseType,
        this.hideCronMessage,
        this.systemUpdate,
        this.showReviewModal,
        this.lastCronRun,
        this.favicon,
        this.authTheme,
        this.authThemeText,
        this.sessionDriver,
        this.allowedFileTypes,
        this.allowedFileSize,
        this.allowMaxNoOfFiles,
        this.datatableRowLimit,
        this.showUpdatePopup,
        this.termsLink,
        this.signUpTerms,
        this.googleCalendarStatus,
        this.googleClientId,
        this.googleClientSecret,
        this.googleCalendarVerificationStatus,
        this.googleId,
        this.name,
        this.token,
        this.companyEmail,
        this.companyPhone,
        this.address,
        this.website,
        this.currencyId,
        this.dateFormat,
        this.datePickerFormat,
        this.timeFormat,
        this.latitude,
        this.longitude,
        this.activeTheme,
        this.lastUpdatedBy,
        this.googleMapKey,
        this.roundedTheme,
        this.frontDesign,
        this.emailVerification,
        this.logoFront,
        this.loginUi,
        this.authCss,
        this.authCssThemeTwo,
        this.newCompanyLocale,
        this.frontendDisable,
        this.setupHomepage,
        this.customHomepageUrl,
        this.expiredMessage,
        this.enableRegister,
        this.registrationOpen,
        this.companyNeedApproval,
        this.email,
        this.logoUrl,
        this.loginBackgroundUrl,
        this.showPublicMessage,
        this.momentDateFormat,
        this.faviconUrl,
        this.logoFrontUrl});

  GlobalSetting.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    globalAppName = json['global_app_name'];
    logo = json['logo'];
    lightLogo = json['light_logo'];
    loginBackground = json['login_background'];
    logoBackgroundColor = json['logo_background_color'];
    headerColor = json['header_color'];
    sidebarLogoStyle = json['sidebar_logo_style'];
    locale = json['locale'];
    hash = json['hash'];
    purchaseCode = json['purchase_code'];
    supportedUntil = json['supported_until'];
    purchasedOn = json['purchased_on'];
    lastLicenseVerifiedAt = json['last_license_verified_at'];
    googleRecaptchaStatus = json['google_recaptcha_status'];
    googleRecaptchaV2Status = json['google_recaptcha_v2_status'];
    googleRecaptchaV2SiteKey = json['google_recaptcha_v2_site_key'];
    googleRecaptchaV2SecretKey = json['google_recaptcha_v2_secret_key'];
    googleRecaptchaV3Status = json['google_recaptcha_v3_status'];
    googleRecaptchaV3SiteKey = json['google_recaptcha_v3_site_key'];
    googleRecaptchaV3SecretKey = json['google_recaptcha_v3_secret_key'];
    appDebug = json['app_debug'];
    currencyConverterKey = json['currency_converter_key'];
    currencyKeyVersion = json['currency_key_version'];
    dedicatedSubdomain = json['dedicated_subdomain'];
    momentFormat = json['moment_format'];
    timezone = json['timezone'];
    rtl = json['rtl'];
    licenseType = json['license_type'];
    hideCronMessage = json['hide_cron_message'];
    systemUpdate = json['system_update'];
    showReviewModal = json['show_review_modal'];
    lastCronRun = json['last_cron_run'];
    favicon = json['favicon'];
    authTheme = json['auth_theme'];
    authThemeText = json['auth_theme_text'];
    sessionDriver = json['session_driver'];
    allowedFileTypes = json['allowed_file_types'];
    allowedFileSize = json['allowed_file_size'];
    allowMaxNoOfFiles = json['allow_max_no_of_files'];
    datatableRowLimit = json['datatable_row_limit'];
    showUpdatePopup = json['show_update_popup'];
    termsLink = json['terms_link'];
    signUpTerms = json['sign_up_terms'];
    googleCalendarStatus = json['google_calendar_status'];
    googleClientId = json['google_client_id'];
    googleClientSecret = json['google_client_secret'];
    googleCalendarVerificationStatus =
    json['google_calendar_verification_status'];
    googleId = json['google_id'];
    name = json['name'];
    token = json['token'];
    companyEmail = json['company_email'];
    companyPhone = json['company_phone'];
    address = json['address'];
    website = json['website'];
    currencyId = json['currency_id'];
    dateFormat = json['date_format'];
    datePickerFormat = json['date_picker_format'];
    timeFormat = json['time_format'];
    latitude = json['latitude'];
    longitude = json['longitude'];
    activeTheme = json['active_theme'];
    lastUpdatedBy = json['last_updated_by'];
    googleMapKey = json['google_map_key'];
    roundedTheme = json['rounded_theme'];
    frontDesign = json['front_design'];
    emailVerification = json['email_verification'];
    logoFront = json['logo_front'];
    loginUi = json['login_ui'];
    authCss = json['auth_css'];
    authCssThemeTwo = json['auth_css_theme_two'];
    newCompanyLocale = json['new_company_locale'];
    frontendDisable = json['frontend_disable'];
    setupHomepage = json['setup_homepage'];
    customHomepageUrl = json['custom_homepage_url'];
    expiredMessage = json['expired_message'];
    enableRegister = json['enable_register'];
    registrationOpen = json['registration_open'];
    companyNeedApproval = json['company_need_approval'];
    email = json['email'];
    logoUrl = json['logo_url'];
    loginBackgroundUrl = json['login_background_url'];
    showPublicMessage = json['show_public_message'];
    momentDateFormat = json['moment_date_format'];
    faviconUrl = json['favicon_url'];
    logoFrontUrl = json['logo_front_url'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['global_app_name'] = this.globalAppName;
    data['logo'] = this.logo;
    data['light_logo'] = this.lightLogo;
    data['login_background'] = this.loginBackground;
    data['logo_background_color'] = this.logoBackgroundColor;
    data['header_color'] = this.headerColor;
    data['sidebar_logo_style'] = this.sidebarLogoStyle;
    data['locale'] = this.locale;
    data['hash'] = this.hash;
    data['purchase_code'] = this.purchaseCode;
    data['supported_until'] = this.supportedUntil;
    data['purchased_on'] = this.purchasedOn;
    data['last_license_verified_at'] = this.lastLicenseVerifiedAt;
    data['google_recaptcha_status'] = this.googleRecaptchaStatus;
    data['google_recaptcha_v2_status'] = this.googleRecaptchaV2Status;
    data['google_recaptcha_v2_site_key'] = this.googleRecaptchaV2SiteKey;
    data['google_recaptcha_v2_secret_key'] = this.googleRecaptchaV2SecretKey;
    data['google_recaptcha_v3_status'] = this.googleRecaptchaV3Status;
    data['google_recaptcha_v3_site_key'] = this.googleRecaptchaV3SiteKey;
    data['google_recaptcha_v3_secret_key'] = this.googleRecaptchaV3SecretKey;
    data['app_debug'] = this.appDebug;
    data['currency_converter_key'] = this.currencyConverterKey;
    data['currency_key_version'] = this.currencyKeyVersion;
    data['dedicated_subdomain'] = this.dedicatedSubdomain;
    data['moment_format'] = this.momentFormat;
    data['timezone'] = this.timezone;
    data['rtl'] = this.rtl;
    data['license_type'] = this.licenseType;
    data['hide_cron_message'] = this.hideCronMessage;
    data['system_update'] = this.systemUpdate;
    data['show_review_modal'] = this.showReviewModal;
    data['last_cron_run'] = this.lastCronRun;
    data['favicon'] = this.favicon;
    data['auth_theme'] = this.authTheme;
    data['auth_theme_text'] = this.authThemeText;
    data['session_driver'] = this.sessionDriver;
    data['allowed_file_types'] = this.allowedFileTypes;
    data['allowed_file_size'] = this.allowedFileSize;
    data['allow_max_no_of_files'] = this.allowMaxNoOfFiles;
    data['datatable_row_limit'] = this.datatableRowLimit;
    data['show_update_popup'] = this.showUpdatePopup;
    data['terms_link'] = this.termsLink;
    data['sign_up_terms'] = this.signUpTerms;
    data['google_calendar_status'] = this.googleCalendarStatus;
    data['google_client_id'] = this.googleClientId;
    data['google_client_secret'] = this.googleClientSecret;
    data['google_calendar_verification_status'] =
        this.googleCalendarVerificationStatus;
    data['google_id'] = this.googleId;
    data['name'] = this.name;
    data['token'] = this.token;
    data['company_email'] = this.companyEmail;
    data['company_phone'] = this.companyPhone;
    data['address'] = this.address;
    data['website'] = this.website;
    data['currency_id'] = this.currencyId;
    data['date_format'] = this.dateFormat;
    data['date_picker_format'] = this.datePickerFormat;
    data['time_format'] = this.timeFormat;
    data['latitude'] = this.latitude;
    data['longitude'] = this.longitude;
    data['active_theme'] = this.activeTheme;
    data['last_updated_by'] = this.lastUpdatedBy;
    data['google_map_key'] = this.googleMapKey;
    data['rounded_theme'] = this.roundedTheme;
    data['front_design'] = this.frontDesign;
    data['email_verification'] = this.emailVerification;
    data['logo_front'] = this.logoFront;
    data['login_ui'] = this.loginUi;
    data['auth_css'] = this.authCss;
    data['auth_css_theme_two'] = this.authCssThemeTwo;
    data['new_company_locale'] = this.newCompanyLocale;
    data['frontend_disable'] = this.frontendDisable;
    data['setup_homepage'] = this.setupHomepage;
    data['custom_homepage_url'] = this.customHomepageUrl;
    data['expired_message'] = this.expiredMessage;
    data['enable_register'] = this.enableRegister;
    data['registration_open'] = this.registrationOpen;
    data['company_need_approval'] = this.companyNeedApproval;
    data['email'] = this.email;
    data['logo_url'] = this.logoUrl;
    data['login_background_url'] = this.loginBackgroundUrl;
    data['show_public_message'] = this.showPublicMessage;
    data['moment_date_format'] = this.momentDateFormat;
    data['favicon_url'] = this.faviconUrl;
    data['logo_front_url'] = this.logoFrontUrl;
    return data;
  }
}

class Teams {
  int? id;
  int? companyId;
  String? teamName;
  dynamic? parentId;
  dynamic? addedBy;
  dynamic? lastUpdatedBy;

  Teams(
      {this.id,
        this.companyId,
        this.teamName,
        this.parentId,
        this.addedBy,
        this.lastUpdatedBy});

  Teams.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    companyId = json['company_id'];
    teamName = json['team_name'];
    parentId = json['parent_id'];
    addedBy = json['added_by'];
    lastUpdatedBy = json['last_updated_by'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['company_id'] = this.companyId;
    data['team_name'] = this.teamName;
    data['parent_id'] = this.parentId;
    data['added_by'] = this.addedBy;
    data['last_updated_by'] = this.lastUpdatedBy;
    return data;
  }
}

class Designations {
  int? id;
  int? companyId;
  String? name;
  int? parentId;
  dynamic? addedBy;
  dynamic? lastUpdatedBy;

  Designations(
      {this.id,
        this.companyId,
        this.name,
        this.parentId,
        this.addedBy,
        this.lastUpdatedBy});

  Designations.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    companyId = json['company_id'];
    name = json['name'];
    parentId = json['parent_id'];
    addedBy = json['added_by'];
    lastUpdatedBy = json['last_updated_by'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['company_id'] = this.companyId;
    data['name'] = this.name;
    data['parent_id'] = this.parentId;
    data['added_by'] = this.addedBy;
    data['last_updated_by'] = this.lastUpdatedBy;
    return data;
  }
}

class Countries {
  int? id;
  String? iso;
  String? name;
  String? nicename;
  String? iso3;
  int? numcode;
  int? phonecode;
  String? nationality;

  Countries(
      {this.id,
        this.iso,
        this.name,
        this.nicename,
        this.iso3,
        this.numcode,
        this.phonecode,
        this.nationality});

  Countries.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    iso = json['iso'];
    name = json['name'];
    nicename = json['nicename'];
    iso3 = json['iso3'];
    numcode = json['numcode'];
    phonecode = json['phonecode'];
    nationality = json['nationality'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['id'] = this.id;
    data['iso'] = this.iso;
    data['name'] = this.name;
    data['nicename'] = this.nicename;
    data['iso3'] = this.iso3;
    data['numcode'] = this.numcode;
    data['phonecode'] = this.phonecode;
    data['nationality'] = this.nationality;
    return data;
  }
}
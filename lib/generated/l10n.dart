// GENERATED CODE - DO NOT MODIFY BY HAND
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'intl/messages_all.dart';

// **************************************************************************
// Generator: Flutter Intl IDE plugin
// Made by Localizely
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, lines_longer_than_80_chars
// ignore_for_file: join_return_with_assignment, prefer_final_in_for_each
// ignore_for_file: avoid_redundant_argument_values, avoid_escaping_inner_quotes

class S {
  S();

  static S? _current;

  static S get current {
    assert(
      _current != null,
      'No instance of S was loaded. Try to initialize the S delegate before accessing S.current.',
    );
    return _current!;
  }

  static const AppLocalizationDelegate delegate = AppLocalizationDelegate();

  static Future<S> load(Locale locale) {
    final name = (locale.countryCode?.isEmpty ?? false)
        ? locale.languageCode
        : locale.toString();
    final localeName = Intl.canonicalizedLocale(name);
    return initializeMessages(localeName).then((_) {
      Intl.defaultLocale = localeName;
      final instance = S();
      S._current = instance;

      return instance;
    });
  }

  static S of(BuildContext context) {
    final instance = S.maybeOf(context);
    assert(
      instance != null,
      'No instance of S present in the widget tree. Did you add S.delegate in localizationsDelegates?',
    );
    return instance!;
  }

  static S? maybeOf(BuildContext context) {
    return Localizations.of<S>(context, S);
  }

  /// `Welcome to WhatsApp`
  String get welcome_title {
    return Intl.message(
      'Welcome to WhatsApp',
      name: 'welcome_title',
      desc: '',
      args: [],
    );
  }

  /// `Read our Privacy Policy. Tap 'Agree and continue' to accept the Terms of Service.`
  String get welcome_subtitle {
    return Intl.message(
      'Read our Privacy Policy. Tap \'Agree and continue\' to accept the Terms of Service.',
      name: 'welcome_subtitle',
      desc: '',
      args: [],
    );
  }

  /// `Privacy Policy`
  String get privacy_policy {
    return Intl.message(
      'Privacy Policy',
      name: 'privacy_policy',
      desc: '',
      args: [],
    );
  }

  /// `Terms of Service`
  String get terms_of_service {
    return Intl.message(
      'Terms of Service',
      name: 'terms_of_service',
      desc: '',
      args: [],
    );
  }

  /// `Agree and continue`
  String get welcome_btn {
    return Intl.message(
      'Agree and continue',
      name: 'welcome_btn',
      desc: '',
      args: [],
    );
  }

  /// `English`
  String get app_language {
    return Intl.message('English', name: 'app_language', desc: '', args: []);
  }

  /// `Enter your phone number`
  String get login_title {
    return Intl.message(
      'Enter your phone number',
      name: 'login_title',
      desc: '',
      args: [],
    );
  }

  /// `WhatsApp will need to verify your phone number. Carrier charges may apply.`
  String get login_subtitle {
    return Intl.message(
      'WhatsApp will need to verify your phone number. Carrier charges may apply.',
      name: 'login_subtitle',
      desc: '',
      args: [],
    );
  }

  /// `What's my number?`
  String get login_subtitle_link {
    return Intl.message(
      'What\'s my number?',
      name: 'login_subtitle_link',
      desc: '',
      args: [],
    );
  }

  /// `Phone number`
  String get login_field_hint {
    return Intl.message(
      'Phone number',
      name: 'login_field_hint',
      desc: '',
      args: [],
    );
  }

  /// `Carrier charges may apply`
  String get login_charges_info {
    return Intl.message(
      'Carrier charges may apply',
      name: 'login_charges_info',
      desc: '',
      args: [],
    );
  }

  /// `Choose a country`
  String get select_country {
    return Intl.message(
      'Choose a country',
      name: 'select_country',
      desc: '',
      args: [],
    );
  }

  /// `Please enter your phone number`
  String get phone_empty_error {
    return Intl.message(
      'Please enter your phone number',
      name: 'phone_empty_error',
      desc: '',
      args: [],
    );
  }

  /// `The phone number is not valid`
  String get phone_invalid_error {
    return Intl.message(
      'The phone number is not valid',
      name: 'phone_invalid_error',
      desc: '',
      args: [],
    );
  }

  /// `Next`
  String get btn_next {
    return Intl.message('Next', name: 'btn_next', desc: '', args: []);
  }

  /// `Processing...`
  String get btn_loading {
    return Intl.message(
      'Processing...',
      name: 'btn_loading',
      desc: '',
      args: [],
    );
  }

  /// `Verify`
  String get btn_verify {
    return Intl.message('Verify', name: 'btn_verify', desc: '', args: []);
  }

  /// `Finish`
  String get btn_finish {
    return Intl.message('Finish', name: 'btn_finish', desc: '', args: []);
  }

  /// `Verifying your number`
  String get otp_title {
    return Intl.message(
      'Verifying your number',
      name: 'otp_title',
      desc: '',
      args: [],
    );
  }

  /// `Waiting to automatically detect an SMS sent to`
  String get otp_subtitle {
    return Intl.message(
      'Waiting to automatically detect an SMS sent to',
      name: 'otp_subtitle',
      desc: '',
      args: [],
    );
  }

  /// `Wrong number?`
  String get otp_wrong_number {
    return Intl.message(
      'Wrong number?',
      name: 'otp_wrong_number',
      desc: '',
      args: [],
    );
  }

  /// `Resend SMS`
  String get otp_resend {
    return Intl.message('Resend SMS', name: 'otp_resend', desc: '', args: []);
  }

  /// `Call Me`
  String get otp_call_me {
    return Intl.message('Call Me', name: 'otp_call_me', desc: '', args: []);
  }

  /// `Test code: 123456 (Tap to auto-fill)`
  String get otp_test_code_hint {
    return Intl.message(
      'Test code: 123456 (Tap to auto-fill)',
      name: 'otp_test_code_hint',
      desc: '',
      args: [],
    );
  }

  /// `Verification code is: 123456`
  String get otp_code_sent_notice {
    return Intl.message(
      'Verification code is: 123456',
      name: 'otp_code_sent_notice',
      desc: '',
      args: [],
    );
  }

  /// `Profile info`
  String get profile_setup_title {
    return Intl.message(
      'Profile info',
      name: 'profile_setup_title',
      desc: '',
      args: [],
    );
  }

  /// `Please provide your name and an optional profile photo`
  String get profile_setup_subtitle {
    return Intl.message(
      'Please provide your name and an optional profile photo',
      name: 'profile_setup_subtitle',
      desc: '',
      args: [],
    );
  }

  /// `Type your name here`
  String get type_your_name {
    return Intl.message(
      'Type your name here',
      name: 'type_your_name',
      desc: '',
      args: [],
    );
  }

  /// `WhatsApp`
  String get app_name {
    return Intl.message('WhatsApp', name: 'app_name', desc: '', args: []);
  }

  /// `Chats`
  String get tab_chats {
    return Intl.message('Chats', name: 'tab_chats', desc: '', args: []);
  }

  /// `Status`
  String get tab_status {
    return Intl.message('Status', name: 'tab_status', desc: '', args: []);
  }

  /// `Calls`
  String get tab_calls {
    return Intl.message('Calls', name: 'tab_calls', desc: '', args: []);
  }

  /// `Community`
  String get tab_community {
    return Intl.message('Community', name: 'tab_community', desc: '', args: []);
  }

  /// `New group`
  String get menu_new_group {
    return Intl.message(
      'New group',
      name: 'menu_new_group',
      desc: '',
      args: [],
    );
  }

  /// `New broadcast`
  String get menu_new_broadcast {
    return Intl.message(
      'New broadcast',
      name: 'menu_new_broadcast',
      desc: '',
      args: [],
    );
  }

  /// `Linked devices`
  String get menu_linked_devices {
    return Intl.message(
      'Linked devices',
      name: 'menu_linked_devices',
      desc: '',
      args: [],
    );
  }

  /// `Starred messages`
  String get menu_starred_messages {
    return Intl.message(
      'Starred messages',
      name: 'menu_starred_messages',
      desc: '',
      args: [],
    );
  }

  /// `Settings`
  String get menu_settings {
    return Intl.message('Settings', name: 'menu_settings', desc: '', args: []);
  }

  /// `Search`
  String get search_label {
    return Intl.message('Search', name: 'search_label', desc: '', args: []);
  }

  /// `Search...`
  String get search_hint {
    return Intl.message('Search...', name: 'search_hint', desc: '', args: []);
  }

  /// `No chats yet`
  String get no_chats {
    return Intl.message('No chats yet', name: 'no_chats', desc: '', args: []);
  }

  /// `No results found`
  String get no_results {
    return Intl.message(
      'No results found',
      name: 'no_results',
      desc: '',
      args: [],
    );
  }

  /// `Message`
  String get message_hint {
    return Intl.message('Message', name: 'message_hint', desc: '', args: []);
  }

  /// `Online`
  String get online {
    return Intl.message('Online', name: 'online', desc: '', args: []);
  }

  /// `typing...`
  String get typing {
    return Intl.message('typing...', name: 'typing', desc: '', args: []);
  }

  /// `Recording...`
  String get recording {
    return Intl.message('Recording...', name: 'recording', desc: '', args: []);
  }

  /// `Document`
  String get document {
    return Intl.message('Document', name: 'document', desc: '', args: []);
  }

  /// `Camera`
  String get camera {
    return Intl.message('Camera', name: 'camera', desc: '', args: []);
  }

  /// `Gallery`
  String get gallery {
    return Intl.message('Gallery', name: 'gallery', desc: '', args: []);
  }

  /// `Audio`
  String get audio {
    return Intl.message('Audio', name: 'audio', desc: '', args: []);
  }

  /// `Location`
  String get location {
    return Intl.message('Location', name: 'location', desc: '', args: []);
  }

  /// `Contact`
  String get contact {
    return Intl.message('Contact', name: 'contact', desc: '', args: []);
  }

  /// `Poll`
  String get poll {
    return Intl.message('Poll', name: 'poll', desc: '', args: []);
  }

  /// `Delete message`
  String get delete_message {
    return Intl.message(
      'Delete message',
      name: 'delete_message',
      desc: '',
      args: [],
    );
  }

  /// `Star message`
  String get star_message {
    return Intl.message(
      'Star message',
      name: 'star_message',
      desc: '',
      args: [],
    );
  }

  /// `Unstar message`
  String get unstar_message {
    return Intl.message(
      'Unstar message',
      name: 'unstar_message',
      desc: '',
      args: [],
    );
  }

  /// `My status`
  String get my_status {
    return Intl.message('My status', name: 'my_status', desc: '', args: []);
  }

  /// `Tap to add status update`
  String get add_status_sub {
    return Intl.message(
      'Tap to add status update',
      name: 'add_status_sub',
      desc: '',
      args: [],
    );
  }

  /// `Recent updates`
  String get recent_updates {
    return Intl.message(
      'Recent updates',
      name: 'recent_updates',
      desc: '',
      args: [],
    );
  }

  /// `Viewed updates`
  String get viewed_updates {
    return Intl.message(
      'Viewed updates',
      name: 'viewed_updates',
      desc: '',
      args: [],
    );
  }

  /// `Type a status`
  String get type_status_hint {
    return Intl.message(
      'Type a status',
      name: 'type_status_hint',
      desc: '',
      args: [],
    );
  }

  /// `Status privacy`
  String get status_privacy {
    return Intl.message(
      'Status privacy',
      name: 'status_privacy',
      desc: '',
      args: [],
    );
  }

  /// `Reply`
  String get reply {
    return Intl.message('Reply', name: 'reply', desc: '', args: []);
  }

  /// `Recent`
  String get recent_calls {
    return Intl.message('Recent', name: 'recent_calls', desc: '', args: []);
  }

  /// `To start calling contacts who have WhatsApp, tap the call button at the bottom of your screen.`
  String get start_call {
    return Intl.message(
      'To start calling contacts who have WhatsApp, tap the call button at the bottom of your screen.',
      name: 'start_call',
      desc: '',
      args: [],
    );
  }

  /// `Incoming`
  String get incoming {
    return Intl.message('Incoming', name: 'incoming', desc: '', args: []);
  }

  /// `Outgoing`
  String get outgoing {
    return Intl.message('Outgoing', name: 'outgoing', desc: '', args: []);
  }

  /// `Missed`
  String get missed {
    return Intl.message('Missed', name: 'missed', desc: '', args: []);
  }

  /// `Ringing...`
  String get ringing {
    return Intl.message('Ringing...', name: 'ringing', desc: '', args: []);
  }

  /// `Calling...`
  String get calling {
    return Intl.message('Calling...', name: 'calling', desc: '', args: []);
  }

  /// `Call ended`
  String get call_ended {
    return Intl.message('Call ended', name: 'call_ended', desc: '', args: []);
  }

  /// `Account`
  String get settings_account {
    return Intl.message(
      'Account',
      name: 'settings_account',
      desc: '',
      args: [],
    );
  }

  /// `Security notifications, change number`
  String get settings_account_sub {
    return Intl.message(
      'Security notifications, change number',
      name: 'settings_account_sub',
      desc: '',
      args: [],
    );
  }

  /// `Privacy`
  String get settings_privacy {
    return Intl.message(
      'Privacy',
      name: 'settings_privacy',
      desc: '',
      args: [],
    );
  }

  /// `Block contacts, disappearing messages`
  String get settings_privacy_sub {
    return Intl.message(
      'Block contacts, disappearing messages',
      name: 'settings_privacy_sub',
      desc: '',
      args: [],
    );
  }

  /// `Chats`
  String get settings_chats {
    return Intl.message('Chats', name: 'settings_chats', desc: '', args: []);
  }

  /// `Theme, wallpapers, chat history`
  String get settings_chats_sub {
    return Intl.message(
      'Theme, wallpapers, chat history',
      name: 'settings_chats_sub',
      desc: '',
      args: [],
    );
  }

  /// `Notifications`
  String get settings_notifications {
    return Intl.message(
      'Notifications',
      name: 'settings_notifications',
      desc: '',
      args: [],
    );
  }

  /// `Message, group & call tones`
  String get settings_notifications_sub {
    return Intl.message(
      'Message, group & call tones',
      name: 'settings_notifications_sub',
      desc: '',
      args: [],
    );
  }

  /// `Storage and data`
  String get settings_storage {
    return Intl.message(
      'Storage and data',
      name: 'settings_storage',
      desc: '',
      args: [],
    );
  }

  /// `Network usage, auto-download`
  String get settings_storage_sub {
    return Intl.message(
      'Network usage, auto-download',
      name: 'settings_storage_sub',
      desc: '',
      args: [],
    );
  }

  /// `App language`
  String get settings_app_language {
    return Intl.message(
      'App language',
      name: 'settings_app_language',
      desc: '',
      args: [],
    );
  }

  /// `Help`
  String get settings_help {
    return Intl.message('Help', name: 'settings_help', desc: '', args: []);
  }

  /// `Help center, contact us, privacy policy`
  String get settings_help_sub {
    return Intl.message(
      'Help center, contact us, privacy policy',
      name: 'settings_help_sub',
      desc: '',
      args: [],
    );
  }

  /// `Invite a friend`
  String get settings_invite {
    return Intl.message(
      'Invite a friend',
      name: 'settings_invite',
      desc: '',
      args: [],
    );
  }

  /// `Log out`
  String get logout {
    return Intl.message('Log out', name: 'logout', desc: '', args: []);
  }

  /// `Theme`
  String get theme_title {
    return Intl.message('Theme', name: 'theme_title', desc: '', args: []);
  }

  /// `System default`
  String get theme_system {
    return Intl.message(
      'System default',
      name: 'theme_system',
      desc: '',
      args: [],
    );
  }

  /// `Light`
  String get theme_light {
    return Intl.message('Light', name: 'theme_light', desc: '', args: []);
  }

  /// `Dark`
  String get theme_dark {
    return Intl.message('Dark', name: 'theme_dark', desc: '', args: []);
  }

  /// `Linked devices`
  String get linked_devices_title {
    return Intl.message(
      'Linked devices',
      name: 'linked_devices_title',
      desc: '',
      args: [],
    );
  }

  /// `Link a device`
  String get link_a_device {
    return Intl.message(
      'Link a device',
      name: 'link_a_device',
      desc: '',
      args: [],
    );
  }

  /// `Device status`
  String get device_status {
    return Intl.message(
      'Device status',
      name: 'device_status',
      desc: '',
      args: [],
    );
  }

  /// `Log out`
  String get log_out_device {
    return Intl.message('Log out', name: 'log_out_device', desc: '', args: []);
  }

  /// `Profile`
  String get profile_title {
    return Intl.message('Profile', name: 'profile_title', desc: '', args: []);
  }

  /// `Name`
  String get name {
    return Intl.message('Name', name: 'name', desc: '', args: []);
  }

  /// `This is not your username or pin. This name will be visible to your WhatsApp contacts.`
  String get name_subtitle {
    return Intl.message(
      'This is not your username or pin. This name will be visible to your WhatsApp contacts.',
      name: 'name_subtitle',
      desc: '',
      args: [],
    );
  }

  /// `About`
  String get about {
    return Intl.message('About', name: 'about', desc: '', args: []);
  }

  /// `Phone`
  String get phone {
    return Intl.message('Phone', name: 'phone', desc: '', args: []);
  }

  /// `We couldn't automatically verify your phone number. Please enter it manually.`
  String get error_auto_verify {
    return Intl.message(
      'We couldn\'t automatically verify your phone number. Please enter it manually.',
      name: 'error_auto_verify',
      desc: '',
      args: [],
    );
  }

  /// `Verification failed. Please try again.`
  String get error_verify_failed {
    return Intl.message(
      'Verification failed. Please try again.',
      name: 'error_verify_failed',
      desc: '',
      args: [],
    );
  }

  /// `An unknown error occurred. Please try again.`
  String get error_unknown {
    return Intl.message(
      'An unknown error occurred. Please try again.',
      name: 'error_unknown',
      desc: '',
      args: [],
    );
  }

  /// `Retry`
  String get retry {
    return Intl.message('Retry', name: 'retry', desc: '', args: []);
  }

  /// `Cancel`
  String get cancel {
    return Intl.message('Cancel', name: 'cancel', desc: '', args: []);
  }

  /// `OK`
  String get ok {
    return Intl.message('OK', name: 'ok', desc: '', args: []);
  }

  /// `Save`
  String get save {
    return Intl.message('Save', name: 'save', desc: '', args: []);
  }

  /// `Copy`
  String get copy {
    return Intl.message('Copy', name: 'copy', desc: '', args: []);
  }

  /// `Forward`
  String get forward {
    return Intl.message('Forward', name: 'forward', desc: '', args: []);
  }

  /// `Pin`
  String get pin {
    return Intl.message('Pin', name: 'pin', desc: '', args: []);
  }

  /// `Unpin`
  String get unpin {
    return Intl.message('Unpin', name: 'unpin', desc: '', args: []);
  }

  /// `Star`
  String get star {
    return Intl.message('Star', name: 'star', desc: '', args: []);
  }

  /// `Unstar`
  String get unstar {
    return Intl.message('Unstar', name: 'unstar', desc: '', args: []);
  }

  /// `Delete`
  String get delete {
    return Intl.message('Delete', name: 'delete', desc: '', args: []);
  }

  /// `Message copied to clipboard`
  String get message_copied {
    return Intl.message(
      'Message copied to clipboard',
      name: 'message_copied',
      desc: '',
      args: [],
    );
  }

  /// `Message forwarded`
  String get message_forwarded {
    return Intl.message(
      'Message forwarded',
      name: 'message_forwarded',
      desc: '',
      args: [],
    );
  }

  /// `New group`
  String get new_group_title {
    return Intl.message(
      'New group',
      name: 'new_group_title',
      desc: '',
      args: [],
    );
  }

  /// `Add participants`
  String get add_participants {
    return Intl.message(
      'Add participants',
      name: 'add_participants',
      desc: '',
      args: [],
    );
  }

  /// `Type group subject here...`
  String get type_group_subject {
    return Intl.message(
      'Type group subject here...',
      name: 'type_group_subject',
      desc: '',
      args: [],
    );
  }

  /// `Create`
  String get create_group {
    return Intl.message('Create', name: 'create_group', desc: '', args: []);
  }

  /// `participants selected`
  String get participants_selected {
    return Intl.message(
      'participants selected',
      name: 'participants_selected',
      desc: '',
      args: [],
    );
  }

  /// `Start conversation`
  String get start_conversation {
    return Intl.message(
      'Start conversation',
      name: 'start_conversation',
      desc: '',
      args: [],
    );
  }

  /// `Enter a phone number registered in this app, including the country code. For groups, put each number on a separate line.`
  String get registered_numbers_help {
    return Intl.message(
      'Enter a phone number registered in this app, including the country code. For groups, put each number on a separate line.',
      name: 'registered_numbers_help',
      desc: '',
      args: [],
    );
  }

  /// `Phone number with country code`
  String get international_phone {
    return Intl.message(
      'Phone number with country code',
      name: 'international_phone',
      desc: '',
      args: [],
    );
  }

  /// `This field is required`
  String get required_field {
    return Intl.message(
      'This field is required',
      name: 'required_field',
      desc: '',
      args: [],
    );
  }

  /// `Feature not connected yet`
  String get feature_unavailable_title {
    return Intl.message(
      'Feature not connected yet',
      name: 'feature_unavailable_title',
      desc: '',
      args: [],
    );
  }

  /// `This feature is still being developed. No call, upload or device connection has been made.`
  String get feature_unavailable_body {
    return Intl.message(
      'This feature is still being developed. No call, upload or device connection has been made.',
      name: 'feature_unavailable_body',
      desc: '',
      args: [],
    );
  }

  /// `This version does not yet support end-to-end encryption.`
  String get chat_security_notice {
    return Intl.message(
      'This version does not yet support end-to-end encryption.',
      name: 'chat_security_notice',
      desc: '',
      args: [],
    );
  }

  /// `A new verification code was sent.`
  String get otp_resent {
    return Intl.message(
      'A new verification code was sent.',
      name: 'otp_resent',
      desc: '',
      args: [],
    );
  }

  /// `Not available`
  String get receipt_unavailable {
    return Intl.message(
      'Not available',
      name: 'receipt_unavailable',
      desc: '',
      args: [],
    );
  }

  /// `Saved to server`
  String get message_sent {
    return Intl.message(
      'Saved to server',
      name: 'message_sent',
      desc: '',
      args: [],
    );
  }
}

class AppLocalizationDelegate extends LocalizationsDelegate<S> {
  const AppLocalizationDelegate();

  List<Locale> get supportedLocales {
    return const <Locale>[
      Locale.fromSubtags(languageCode: 'en'),
      Locale.fromSubtags(languageCode: 'ar'),
    ];
  }

  @override
  bool isSupported(Locale locale) => _isSupported(locale);
  @override
  Future<S> load(Locale locale) => S.load(locale);
  @override
  bool shouldReload(AppLocalizationDelegate old) => false;

  bool _isSupported(Locale locale) {
    for (var supportedLocale in supportedLocales) {
      if (supportedLocale.languageCode == locale.languageCode) {
        return true;
      }
    }
    return false;
  }
}

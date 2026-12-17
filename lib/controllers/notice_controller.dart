import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:unimi_app/data/unimi_data_source_provider.dart';
import 'package:unimi_app/models/notice.dart';

part 'notice_controller.g.dart';

/// The full text of the notice at [url], downloaded while its page is open.
@riverpod
Future<NoticeDetail> noticeDetail(Ref ref, String url) =>
    ref.read(unimiDataSourceProvider).fetchNotice(url);

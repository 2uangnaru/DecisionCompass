import 'dart:async';

import 'package:decision_compass/services/banner_ad.dart';
import 'package:flutter/material.dart';

import 'ads_test_fakes.dart';

class FakeBannerHandle implements BannerHandle {
  FakeBannerHandle(this.size, this.callbacks, this.index);
  @override
  final BannerSize size;
  final BannerCallbacks callbacks;
  final int index;
  int loads = 0, disposals = 0;
  bool throwOnLoad = false;
  @override
  Future<void> load() async {
    loads++;
    if (throwOnLoad) throw StateError('sdk-private-payload');
  }

  @override
  Widget buildView() =>
      ColoredBox(key: Key('fake_native_banner_$index'), color: Colors.blue);
  @override
  Future<void> dispose() async => disposals++;
}

class FakeMountedBannerHandle extends FakeBannerHandle
    implements MountedBannerHandle {
  FakeMountedBannerHandle(super.size, super.callbacks, super.index);

  bool visible = false;

  @override
  void setVisible(bool visible) => this.visible = visible;
}

class FakeBannerBackend extends FakeAdsBackend implements BannerBackend {
  final banners = <FakeBannerHandle>[];
  Completer<BannerHandle?>? pendingCreation;
  bool throwOnCreate = false, throwOnBannerLoad = false, noSize = false;
  bool mountBeforeLoad = false;
  int bannerHeight = 50;
  @override
  Future<BannerHandle?> createBanner({
    required int width,
    required BannerCallbacks callbacks,
  }) async {
    if (throwOnCreate) throw StateError('sdk-private-payload');
    if (noSize) return null;
    final size = BannerSize(width, bannerHeight);
    final ad = mountBeforeLoad
        ? FakeMountedBannerHandle(size, callbacks, banners.length)
        : FakeBannerHandle(size, callbacks, banners.length);
    ad.throwOnLoad = throwOnBannerLoad;
    banners.add(ad);
    return pendingCreation?.future ?? ad;
  }
}

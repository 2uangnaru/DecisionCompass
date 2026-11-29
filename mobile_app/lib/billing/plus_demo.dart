import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'plus_billing.dart';

/// Demo billing for owner previews before any store account exists.
///
/// Only a DEBUG build started with `--dart-define=PLUS_DEMO_BILLING=true`
/// uses it. A release build can never: [kDebugMode] is a compile-time false
/// there, so this path is not even compiled in.
bool plusDemoBillingEnabled({
  bool debug = kDebugMode,
  bool requested = const bool.fromEnvironment('PLUS_DEMO_BILLING'),
}) => debug && requested;

/// Demo billing only engages when VIP itself ([plusEnabled]) is also enabled,
/// so debug builds run with `--dart-define=PLUS_DEMO_BILLING=true` still keep
/// VIP hidden while `PLUS_ENABLED` defaults to false.
bool effectiveDemoPlusBilling({
  bool plusEnabled = PlusBillingConfig.plusEnabled,
  bool? demoBilling,
}) => plusEnabled && (demoBilling ?? plusDemoBillingEnabled());

/// Proofs from the demo store carry this source; nothing else accepts it.
const plusDemoSource = 'astracue_demo';

/// Stands in for Play Billing: Buy "purchases" after a short pause, Restore
/// finds a demo purchase made earlier on this install. No money, no network.
class DemoPlusStore implements PlusStore {
  DemoPlusStore({this.delay = const Duration(milliseconds: 600)});

  final Duration delay;
  static const ownedKey = 'plus_demo_owned_v1';
  static const ownedProductsKey = 'plus_demo_owned_products_v1';
  final _updates = StreamController<List<PlusPurchaseUpdate>>.broadcast();

  @override
  Stream<List<PlusPurchaseUpdate>> get updates => _updates.stream;

  @override
  Future<bool> isAvailable() async => true;

  @override
  Future<PlusProduct?> queryProduct(String productId) async => PlusProduct(
    id: productId,
    price: '',
    currencyCode: '',
    rawPrice: 0,
    isPreview: true,
  );

  PlusPurchaseUpdate _owned(String productId, PlusPurchaseStatus status) =>
      PlusPurchaseUpdate(
        productId: productId,
        status: status,
        proof: PlusPurchaseProof(
          productId: productId,
          purchaseId: 'demo-$productId',
          serverVerificationData: 'demo-$productId',
          source: plusDemoSource,
        ),
      );

  @override
  Future<bool> buy(PlusProduct product) async {
    unawaited(
      Future<void>.delayed(delay, () async {
        final prefs = await SharedPreferences.getInstance();
        final owned = (prefs.getStringList(ownedProductsKey) ?? const <String>[])
            .toSet()
          ..add(product.id);
        await prefs.setStringList(ownedProductsKey, owned.toList());
        if (product.id == PlusBillingConfig.defaultProductId ||
            product.id == PlusBillingConfig.defaultUpgradeProductId) {
          await prefs.setBool(ownedKey, true);
        }
        _updates.add([_owned(product.id, PlusPurchaseStatus.purchased)]);
      }),
    );
    return true;
  }

  @override
  Future<void> restore() async {
    final prefs = await SharedPreferences.getInstance();
    final owned = <String>{
      ...?prefs.getStringList(ownedProductsKey),
      if (prefs.getBool(ownedKey) ?? false) PlusBillingConfig.defaultProductId,
    };
    if (owned.isNotEmpty) {
      _updates.add([
        for (final id in owned) _owned(id, PlusPurchaseStatus.restored),
      ]);
    }
  }

  @override
  Future<bool> complete(PlusPurchaseUpdate update) async => true;
}

/// Accepts demo proofs only; a real store receipt is never "valid" here.
class DemoPlusVerifier implements PlusPurchaseVerifier {
  const DemoPlusVerifier();
  @override
  bool get isConfigured => true;
  @override
  Future<PlusVerdict> verify(PlusPurchaseProof proof) async =>
      proof.source == plusDemoSource ? PlusVerdict.valid : PlusVerdict.invalid;
}

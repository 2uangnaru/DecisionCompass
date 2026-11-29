import 'analytics/analytics_service.dart';
import 'billing/plus_entitlement.dart';
import 'data/current_context_provider.dart';
import 'data/daily_brief_provider.dart';
import 'data/daily_energy_insight_deck.dart';
import 'data/guidance_lock_store.dart';
import 'data/home_description_deck.dart';
import 'data/history_repository.dart';
import 'data/locale_controller.dart';
import 'data/profile_repository.dart';
import 'data/reading_quota_controller.dart';
import 'data/ritual_tut_store.dart';
import 'data/reading_repository.dart';
import 'services/ad_service.dart';

/// Everything the reading flow needs from outside the widget tree, passed down
/// by constructor so no page ever builds an HTTP client or touches a plugin
/// directly.
class ReadingDependencies {
  const ReadingDependencies({
    required this.repository,
    required this.contextProvider,
    required this.historyRepository,
    required this.profileRepository,
    required this.dailyBriefProvider,
    required this.homeDescriptionDeck,
    required this.dailyEnergyInsights,
    required this.localeController,
    this.analytics = const NoopAnalyticsService(),
    this.quotaManager = const NoopReadingQuotaController(),
    this.adService = const NoOpAdService(),
    this.adsEnabled = true,
    this.plusEnabled = true,
    this.privacyPolicyUrl = '',
    this.guidanceLocks,
    this.plus,
    this.ritualTutStore,
    this.nowUtc = _systemNowUtc,
    this.nowLocal = _systemNowLocal,
  });

  final ReadingRepository repository;
  final CurrentContextProvider contextProvider;
  final HistoryRepository historyRepository;
  final ProfileRepository profileRepository;
  final DailyBriefProvider dailyBriefProvider;

  /// Deals Home's rotating description, one per local calendar day.
  final HomeDescriptionDeck homeDescriptionDeck;

  /// Deals the Daily Energy insight for a date and tone, and remembers
  /// which have been read. Shared by Home and Result so opening one clears
  /// the unread mark on the other.
  final DailyEnergyInsightController dailyEnergyInsights;

  /// The language every screen renders in. A [ChangeNotifier] so a switch on
  /// the welcome screen re-renders the whole flow at once, with no screen left
  /// behind in the previous language.
  final LocaleController localeController;
  final AnalyticsService analytics;
  final ReadingQuotaController quotaManager;
  final AdService adService;

  /// Whether ad-gated unlocks and rewarded prompts are active in this build.
  /// Android release uses the configured AdMob IDs or the explicit
  /// `ADS_ENABLED` flag. Tests default to `true` to exercise ad flows.
  final bool adsEnabled;

  /// Whether AstraCue Plus / VIP UI and billing are active in this build.
  /// Production defaults to `false` until `--dart-define=PLUS_ENABLED=true` is
  /// supplied; tests default to `true` to keep exercising Plus flows.
  final bool plusEnabled;

  /// Optional HTTPS Privacy Policy URL supplied via
  /// `--dart-define=PRIVACY_POLICY_URL=https://...`.
  final String privacyPolicyUrl;

  /// Null (tests, previews) never locks Action Guidance.
  final GuidanceLockStore? guidanceLocks;

  /// The single Plus / Lite entitlement source. Null (tests, previews) is never
  /// active and cannot check out.
  final PlusEntitlementController? plus;
  AccessTier get accessTier =>
      plusEnabled ? (plus?.tier ?? AccessTier.free) : AccessTier.free;
  bool get plusActive => accessTier == AccessTier.plus;
  bool get liteActive => accessTier == AccessTier.lite;
  bool get adFreeActive => accessTier != AccessTier.free;
  bool get skipCooldownActive => accessTier != AccessTier.free;
  bool get canViewLongTerm => accessTier == AccessTier.plus;
  bool get canViewWeekAndMonth => accessTier == AccessTier.plus;
  bool get canViewQuarterAndYear => accessTier == AccessTier.plus;

  /// Remembers whether the first-time Reveal orb hand tutorial was dismissed.
  final RitualTutStore? ritualTutStore;

  /// Injected so tests can pin the instant a Reveal tap records.
  final DateTime Function() nowUtc;

  /// The device's wall clock, used only to mute time periods that are already
  /// over. It is separate from [nowUtc] so tests can pin an hour of the day
  /// without depending on the host machine's timezone.
  final DateTime Function() nowLocal;

  static DateTime _systemNowUtc() => DateTime.now().toUtc();

  static DateTime _systemNowLocal() => DateTime.now();
}

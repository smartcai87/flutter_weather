import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalCupertinoLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalCupertinoLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('zh'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Flutter Weather'**
  String get appTitle;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @partlyCloudy.
  ///
  /// In en, this message translates to:
  /// **'Partly cloudy'**
  String get partlyCloudy;

  /// No description provided for @cloudy.
  ///
  /// In en, this message translates to:
  /// **'Cloudy'**
  String get cloudy;

  /// No description provided for @fog.
  ///
  /// In en, this message translates to:
  /// **'Fog'**
  String get fog;

  /// No description provided for @drizzle.
  ///
  /// In en, this message translates to:
  /// **'Drizzle'**
  String get drizzle;

  /// No description provided for @rain.
  ///
  /// In en, this message translates to:
  /// **'Rain'**
  String get rain;

  /// No description provided for @heavyRain.
  ///
  /// In en, this message translates to:
  /// **'Heavy rain'**
  String get heavyRain;

  /// No description provided for @freezingRain.
  ///
  /// In en, this message translates to:
  /// **'Freezing rain'**
  String get freezingRain;

  /// No description provided for @snow.
  ///
  /// In en, this message translates to:
  /// **'Snow'**
  String get snow;

  /// No description provided for @heavySnow.
  ///
  /// In en, this message translates to:
  /// **'Heavy snow'**
  String get heavySnow;

  /// No description provided for @thunder.
  ///
  /// In en, this message translates to:
  /// **'Thunderstorm'**
  String get thunder;

  /// No description provided for @sayRainIn.
  ///
  /// In en, this message translates to:
  /// **'{who, select, nori{Rain in about {minutes} min… time to stock up on snacks.} paige{Rain begins in about {minutes} minutes. Please prepare.} puff{Rain in {minutes} minutes! Heads up!} other{Rain in about {minutes} min.}}'**
  String sayRainIn(String who, int minutes);

  /// No description provided for @sayRainStops.
  ///
  /// In en, this message translates to:
  /// **'{who, select, nori{Rain stops in about {minutes} min… one more rice ball, then.} paige{The rain stops in about {minutes} minutes. I checked twice.} puff{Just {minutes} more minutes and the rain stops!} other{Rain should stop in about {minutes} min.}}'**
  String sayRainStops(String who, int minutes);

  /// No description provided for @sayRainEases.
  ///
  /// In en, this message translates to:
  /// **'{who, select, nori{Rain eases in about {minutes} min… one more rice ball, then.} paige{The rain eases in about {minutes} minutes. I checked twice.} puff{Just {minutes} more minutes and the rain eases off!} other{Rain should ease in about {minutes} min.}}'**
  String sayRainEases(String who, int minutes);

  /// No description provided for @sayRainAt.
  ///
  /// In en, this message translates to:
  /// **'{who, select, nori{Rain likely around {time}… eat well before then.} paige{Rain is likely around {time}. I have made a note.} puff{Rain is likely around {time}, so set off early!} other{Rain likely around {time}.}}'**
  String sayRainAt(String who, String time);

  /// No description provided for @saySnowIn.
  ///
  /// In en, this message translates to:
  /// **'{who, select, nori{Snow in about {minutes} min… I want soup.} paige{Snow begins in about {minutes} minutes. Please prepare.} puff{Snow in {minutes} minutes! Look up!} other{Snow in about {minutes} min.}}'**
  String saySnowIn(String who, int minutes);

  /// No description provided for @saySnowStops.
  ///
  /// In en, this message translates to:
  /// **'{who, select, nori{Snow stops in about {minutes} min… one more soup, then.} paige{The snow stops in about {minutes} minutes. I checked twice.} puff{Just {minutes} more minutes and the snow stops!} other{Snow should stop in about {minutes} min.}}'**
  String saySnowStops(String who, int minutes);

  /// No description provided for @saySnowEases.
  ///
  /// In en, this message translates to:
  /// **'{who, select, nori{Snow eases in about {minutes} min… one more soup, then.} paige{The snow eases in about {minutes} minutes. I checked twice.} puff{Just {minutes} more minutes and the snow eases off!} other{Snow should ease in about {minutes} min.}}'**
  String saySnowEases(String who, int minutes);

  /// No description provided for @saySnowAt.
  ///
  /// In en, this message translates to:
  /// **'{who, select, nori{Snow likely around {time}… hotpot weather.} paige{Snow is likely around {time}. I have made a note.} puff{Snow is likely around {time}. I can’t wait!} other{Snow likely around {time}.}}'**
  String saySnowAt(String who, String time);

  /// No description provided for @sayClear.
  ///
  /// In en, this message translates to:
  /// **'{who, select, nori{It’s sunny out… best napping weather there is.} paige{Clear. No real rain in the next 12 hours.} puff{Clear skies! Go out and play!} other{Clear. No real rain in the next 12 hours.}}'**
  String sayClear(String who);

  /// No description provided for @sayClearNight.
  ///
  /// In en, this message translates to:
  /// **'{who, select, nori{A clear night… one last snack, then bed.} paige{A clear night. No real rain in the next 12 hours.} puff{A clear night! Look up at the stars!} other{A clear night. No real rain in the next 12 hours.}}'**
  String sayClearNight(String who);

  /// No description provided for @sayClouds.
  ///
  /// In en, this message translates to:
  /// **'{who, select, nori{{sky}, no real rain… a good day to do nothing.} paige{{sky}. No real rain in the next 12 hours.} puff{{sky}, but no real rain to spoil it!} other{{sky}. No real rain in the next 12 hours.}}'**
  String sayClouds(String who, String sky);

  /// No description provided for @sayFog.
  ///
  /// In en, this message translates to:
  /// **'{who, select, nori{Fog… like someone just opened a steamer.} paige{Fog. You can’t see far, so take care.} puff{Fog! It’s like walking inside a cloud!} other{Foggy.}}'**
  String sayFog(String who);

  /// No description provided for @sayRaining.
  ///
  /// In en, this message translates to:
  /// **'{who, select, nori{{sky} for a while yet… so I’ll eat for a while yet.} paige{{sky}. It looks set to continue for a while.} puff{{sky} for a while yet. Puddle time!} other{{sky} for a while yet.}}'**
  String sayRaining(String who, String sky);

  /// No description provided for @saySnowing.
  ///
  /// In en, this message translates to:
  /// **'{who, select, nori{{sky} for a while yet… it looks like sugar.} paige{{sky}. It looks set to continue for a while.} puff{{sky} for a while yet. Look outside!} other{{sky} for a while yet.}}'**
  String saySnowing(String who, String sky);

  /// No description provided for @sayThunder.
  ///
  /// In en, this message translates to:
  /// **'{who, select, nori{Thunder… stay in. I’ll be under the desk.} paige{Thunderstorm. Please stay indoors, away from open ground.} puff{Thunder! Stay in until it passes!} other{Thunderstorm. Stay indoors if you can.}}'**
  String sayThunder(String who);

  /// No description provided for @sayWear.
  ///
  /// In en, this message translates to:
  /// **'{who, select, nori{Wear {outfit}, okay?} paige{Please wear {outfit}.} puff{Grab {outfit} and let’s go!} other{Wear {outfit}.}}'**
  String sayWear(String who, String outfit);

  /// No description provided for @sayWearUmbrella.
  ///
  /// In en, this message translates to:
  /// **'{who, select, nori{Wear {outfit}, and bring an umbrella, okay?} paige{Please wear {outfit}, and bring an umbrella.} puff{Grab {outfit}, your umbrella, and let’s go!} other{Wear {outfit}, and bring an umbrella.}}'**
  String sayWearUmbrella(String who, String outfit);

  /// No description provided for @sayWearSunscreen.
  ///
  /// In en, this message translates to:
  /// **'{who, select, nori{Wear {outfit}, and sunscreen, okay?} paige{Please wear {outfit}, and sunscreen.} puff{Grab {outfit}, your sunscreen, and let’s go!} other{Wear {outfit}, and sunscreen.}}'**
  String sayWearSunscreen(String who, String outfit);

  /// No description provided for @sayPeek.
  ///
  /// In en, this message translates to:
  /// **'{who, select, nori{{time}: {sky}, {temp}… plenty of time to eat first.} paige{At {time}, expect {sky}, {temp}.} puff{{time} will be {sky}, {temp}!} other{{time}: {sky}, {temp}.}}'**
  String sayPeek(String who, String time, String sky, String temp);

  /// No description provided for @sayDay.
  ///
  /// In en, this message translates to:
  /// **'{who, select, nori{{day}: {sky}, {low} to {high}… decided what to eat yet?} paige{{day}: {sky}, {low} to {high}.} puff{{day} brings {sky}, {low} to {high}!} other{{day}: {sky}, {low} to {high}.}}'**
  String sayDay(String who, String day, String sky, String low, String high);

  /// No description provided for @sayWait.
  ///
  /// In en, this message translates to:
  /// **'{who, select, nori{Hang on… I’m looking out of the window.} paige{Reading the data. One moment.} puff{I’ll fly up for a look. Back in a second!} other{Loading the weather.}}'**
  String sayWait(String who);

  /// No description provided for @sayFailed.
  ///
  /// In en, this message translates to:
  /// **'{who, select, nori{No signal… I’ll have a snack.} paige{I couldn’t get the data. Please check your connection.} puff{Oh no, the sky isn’t answering!} other{Couldn’t load the weather.}}'**
  String sayFailed(String who);

  /// No description provided for @sayHello.
  ///
  /// In en, this message translates to:
  /// **'{who, select, nori{Hi, I’m Nori… whose weather shall we start with?} paige{Hello, I’m Paige. Which city should I observe?} puff{Hey, I’m Puff! Where are we going today?} other{Whose weather would you like?}}'**
  String sayHello(String who);

  /// No description provided for @sayPoked.
  ///
  /// In en, this message translates to:
  /// **'{who, select, nori{{n, select, 0{Ow… I nearly dropped my snack.} 1{Poking me won’t change the weather…} other{Mm… once more and you owe me lunch.}}} paige{{n, select, 0{Please don’t poke the observer.} 1{My ribbon… one moment, please.} other{Noted: poked again.}}} puff{{n, select, 0{Whoa! You made me jump!} 1{Hee hee, that tickles!} other{Do that again and I’ll fly away!}}} other{}}'**
  String sayPoked(String who, String n);

  /// No description provided for @warmerThanYesterday.
  ///
  /// In en, this message translates to:
  /// **'{degrees} warmer than this time yesterday.'**
  String warmerThanYesterday(String degrees);

  /// No description provided for @colderThanYesterday.
  ///
  /// In en, this message translates to:
  /// **'{degrees} colder than this time yesterday.'**
  String colderThanYesterday(String degrees);

  /// No description provided for @sameAsYesterday.
  ///
  /// In en, this message translates to:
  /// **'About the same as yesterday.'**
  String get sameAsYesterday;

  /// No description provided for @hoursAhead.
  ///
  /// In en, this message translates to:
  /// **'{hours}h ahead of you'**
  String hoursAhead(String hours);

  /// No description provided for @hoursBehind.
  ///
  /// In en, this message translates to:
  /// **'{hours}h behind you'**
  String hoursBehind(String hours);

  /// No description provided for @now.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get now;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @tomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get tomorrow;

  /// No description provided for @next24Hours.
  ///
  /// In en, this message translates to:
  /// **'Next 24 hours'**
  String get next24Hours;

  /// No description provided for @dragHint.
  ///
  /// In en, this message translates to:
  /// **'Drag to look ahead'**
  String get dragHint;

  /// No description provided for @nextDays.
  ///
  /// In en, this message translates to:
  /// **'Next days'**
  String get nextDays;

  /// No description provided for @factsNow.
  ///
  /// In en, this message translates to:
  /// **'{temp} now, {low} to {high} today.'**
  String factsNow(String temp, String low, String high);

  /// No description provided for @range.
  ///
  /// In en, this message translates to:
  /// **'{low} to {high}'**
  String range(String low, String high);

  /// No description provided for @backToToday.
  ///
  /// In en, this message translates to:
  /// **'Back to today'**
  String get backToToday;

  /// No description provided for @presenter.
  ///
  /// In en, this message translates to:
  /// **'Presenter'**
  String get presenter;

  /// No description provided for @presenterIs.
  ///
  /// In en, this message translates to:
  /// **'Presented by {name}'**
  String presenterIs(String name);

  /// No description provided for @presenterNext.
  ///
  /// In en, this message translates to:
  /// **'Switch presenter'**
  String get presenterNext;

  /// No description provided for @presenterNori.
  ///
  /// In en, this message translates to:
  /// **'Nori'**
  String get presenterNori;

  /// No description provided for @presenterPaige.
  ///
  /// In en, this message translates to:
  /// **'Paige'**
  String get presenterPaige;

  /// No description provided for @presenterPuff.
  ///
  /// In en, this message translates to:
  /// **'Puff'**
  String get presenterPuff;

  /// No description provided for @presenterNone.
  ///
  /// In en, this message translates to:
  /// **'Words only'**
  String get presenterNone;

  /// No description provided for @wearHeavyCoat.
  ///
  /// In en, this message translates to:
  /// **'your heaviest coat, a hat and gloves'**
  String get wearHeavyCoat;

  /// No description provided for @wearWinterCoat.
  ///
  /// In en, this message translates to:
  /// **'a winter coat and scarf'**
  String get wearWinterCoat;

  /// No description provided for @wearCoat.
  ///
  /// In en, this message translates to:
  /// **'a warm coat'**
  String get wearCoat;

  /// No description provided for @wearJacket.
  ///
  /// In en, this message translates to:
  /// **'a jacket or sweater'**
  String get wearJacket;

  /// No description provided for @wearLayers.
  ///
  /// In en, this message translates to:
  /// **'light layers'**
  String get wearLayers;

  /// No description provided for @wearTshirt.
  ///
  /// In en, this message translates to:
  /// **'a T-shirt'**
  String get wearTshirt;

  /// No description provided for @wearBreezy.
  ///
  /// In en, this message translates to:
  /// **'your lightest clothes'**
  String get wearBreezy;

  /// No description provided for @outside.
  ///
  /// In en, this message translates to:
  /// **'Best time outside'**
  String get outside;

  /// No description provided for @outsideNone.
  ///
  /// In en, this message translates to:
  /// **'No two dry hours left in daylight'**
  String get outsideNone;

  /// No description provided for @outsideTomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow, {range}'**
  String outsideTomorrow(String range);

  /// No description provided for @feelsLike.
  ///
  /// In en, this message translates to:
  /// **'Feels like'**
  String get feelsLike;

  /// No description provided for @feelsSame.
  ///
  /// In en, this message translates to:
  /// **'Close to the real temperature'**
  String get feelsSame;

  /// No description provided for @feelsWarmer.
  ///
  /// In en, this message translates to:
  /// **'Warmer than it reads'**
  String get feelsWarmer;

  /// No description provided for @feelsColder.
  ///
  /// In en, this message translates to:
  /// **'Colder than it reads'**
  String get feelsColder;

  /// No description provided for @wind.
  ///
  /// In en, this message translates to:
  /// **'Wind'**
  String get wind;

  /// No description provided for @gusts.
  ///
  /// In en, this message translates to:
  /// **'Gusts {speed}'**
  String gusts(String speed);

  /// No description provided for @humidity.
  ///
  /// In en, this message translates to:
  /// **'Humidity'**
  String get humidity;

  /// No description provided for @dewPoint.
  ///
  /// In en, this message translates to:
  /// **'Dew point {temp}'**
  String dewPoint(String temp);

  /// No description provided for @uvIndex.
  ///
  /// In en, this message translates to:
  /// **'UV index'**
  String get uvIndex;

  /// No description provided for @uvPeak.
  ///
  /// In en, this message translates to:
  /// **'Peaks at {value} today'**
  String uvPeak(String value);

  /// No description provided for @sunset.
  ///
  /// In en, this message translates to:
  /// **'Sunset'**
  String get sunset;

  /// No description provided for @sunrise.
  ///
  /// In en, this message translates to:
  /// **'Sunrise'**
  String get sunrise;

  /// No description provided for @sunriseAt.
  ///
  /// In en, this message translates to:
  /// **'Sunrise {time}'**
  String sunriseAt(String time);

  /// No description provided for @sunsetAt.
  ///
  /// In en, this message translates to:
  /// **'Sunset {time}'**
  String sunsetAt(String time);

  /// No description provided for @sunNever.
  ///
  /// In en, this message translates to:
  /// **'No sunrise or sunset today'**
  String get sunNever;

  /// No description provided for @welcomeBody.
  ///
  /// In en, this message translates to:
  /// **'Start with where you are, or any city in the world.'**
  String get welcomeBody;

  /// No description provided for @useMyLocation.
  ///
  /// In en, this message translates to:
  /// **'Use my location'**
  String get useMyLocation;

  /// No description provided for @searchCity.
  ///
  /// In en, this message translates to:
  /// **'Search for a city'**
  String get searchCity;

  /// No description provided for @myLocation.
  ///
  /// In en, this message translates to:
  /// **'My location'**
  String get myLocation;

  /// No description provided for @locationDenied.
  ///
  /// In en, this message translates to:
  /// **'Location is off for this app. Turn it on in Settings, or search for a city.'**
  String get locationDenied;

  /// No description provided for @locationFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t find your location. Try again, or search for a city.'**
  String get locationFailed;

  /// No description provided for @openSettings.
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get openSettings;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @cities.
  ///
  /// In en, this message translates to:
  /// **'Cities'**
  String get cities;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @noResults.
  ///
  /// In en, this message translates to:
  /// **'No city matches “{query}”. Check the spelling, or try its English name.'**
  String noResults(String query);

  /// No description provided for @searchFailed.
  ///
  /// In en, this message translates to:
  /// **'Search needs a connection. Check it and try again.'**
  String get searchFailed;

  /// No description provided for @citiesEmpty.
  ///
  /// In en, this message translates to:
  /// **'Cities you add appear here.'**
  String get citiesEmpty;

  /// No description provided for @loadFailedBody.
  ///
  /// In en, this message translates to:
  /// **'Check your connection and try again.'**
  String get loadFailedBody;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @updatedAt.
  ///
  /// In en, this message translates to:
  /// **'Updated {time}'**
  String updatedAt(String time);

  /// No description provided for @offlineSince.
  ///
  /// In en, this message translates to:
  /// **'Offline. Last updated {time}'**
  String offlineSince(String time);

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'Use system'**
  String get languageSystem;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageChinese.
  ///
  /// In en, this message translates to:
  /// **'中文'**
  String get languageChinese;

  /// No description provided for @originalLicences.
  ///
  /// In en, this message translates to:
  /// **'Original licence documents'**
  String get originalLicences;

  /// No description provided for @temperature.
  ///
  /// In en, this message translates to:
  /// **'Temperature'**
  String get temperature;

  /// No description provided for @clock.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get clock;

  /// No description provided for @clockSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get clockSystem;

  /// No description provided for @clock12.
  ///
  /// In en, this message translates to:
  /// **'12-hour'**
  String get clock12;

  /// No description provided for @clock24.
  ///
  /// In en, this message translates to:
  /// **'24-hour'**
  String get clock24;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @projectSummary.
  ///
  /// In en, this message translates to:
  /// **'Flutter Weather is a free, open-source personal project with no profit motive, ads or in-app purchases.'**
  String get projectSummary;

  /// No description provided for @sourceCode.
  ///
  /// In en, this message translates to:
  /// **'View source on GitHub'**
  String get sourceCode;

  /// No description provided for @codeLicence.
  ///
  /// In en, this message translates to:
  /// **'Code licence · MIT'**
  String get codeLicence;

  /// No description provided for @licenceScope.
  ///
  /// In en, this message translates to:
  /// **'The MIT licence covers original code the project has the right to license. You may modify, distribute and use that code commercially. Keep the copyright and permission notices. Third-party software and data have their own terms.'**
  String get licenceScope;

  /// No description provided for @licenceLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not read the licence file.'**
  String get licenceLoadFailed;

  /// No description provided for @packageLicences.
  ///
  /// In en, this message translates to:
  /// **'Third-party software licences'**
  String get packageLicences;

  /// No description provided for @artworkHeading.
  ///
  /// In en, this message translates to:
  /// **'Characters and artwork'**
  String get artworkHeading;

  /// No description provided for @artworkScope.
  ///
  /// In en, this message translates to:
  /// **'The three presenters are unofficial fan adaptations. Their designs, animations, portraits and widget images are outside the MIT code licence. The respective owners retain their rights.'**
  String get artworkScope;

  /// No description provided for @artworkCredits.
  ///
  /// In en, this message translates to:
  /// **'Dafeiyu artwork and licences'**
  String get artworkCredits;

  /// No description provided for @paigeCredits.
  ///
  /// In en, this message translates to:
  /// **'Claude artwork and credits'**
  String get paigeCredits;

  /// No description provided for @puffCredits.
  ///
  /// In en, this message translates to:
  /// **'GPT artwork and credits'**
  String get puffCredits;

  /// No description provided for @privacy.
  ///
  /// In en, this message translates to:
  /// **'No account or tracking. You can search for a city without sharing your location. Forecast requests use coordinates rounded to two decimal places.'**
  String get privacy;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}

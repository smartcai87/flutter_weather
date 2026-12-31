// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Flutter Weather';

  @override
  String get clear => 'Clear';

  @override
  String get partlyCloudy => 'Partly cloudy';

  @override
  String get cloudy => 'Cloudy';

  @override
  String get fog => 'Fog';

  @override
  String get drizzle => 'Drizzle';

  @override
  String get rain => 'Rain';

  @override
  String get heavyRain => 'Heavy rain';

  @override
  String get freezingRain => 'Freezing rain';

  @override
  String get snow => 'Snow';

  @override
  String get heavySnow => 'Heavy snow';

  @override
  String get thunder => 'Thunderstorm';

  @override
  String sayRainIn(String who, int minutes) {
    String _temp0 = intl.Intl.selectLogic(who, {
      'nori': 'Rain in about $minutes min… time to stock up on snacks.',
      'paige': 'Rain begins in about $minutes minutes. Please prepare.',
      'puff': 'Rain in $minutes minutes! Heads up!',
      'other': 'Rain in about $minutes min.',
    });
    return '$_temp0';
  }

  @override
  String sayRainStops(String who, int minutes) {
    String _temp0 = intl.Intl.selectLogic(who, {
      'nori': 'Rain stops in about $minutes min… one more rice ball, then.',
      'paige': 'The rain stops in about $minutes minutes. I checked twice.',
      'puff': 'Just $minutes more minutes and the rain stops!',
      'other': 'Rain should stop in about $minutes min.',
    });
    return '$_temp0';
  }

  @override
  String sayRainEases(String who, int minutes) {
    String _temp0 = intl.Intl.selectLogic(who, {
      'nori': 'Rain eases in about $minutes min… one more rice ball, then.',
      'paige': 'The rain eases in about $minutes minutes. I checked twice.',
      'puff': 'Just $minutes more minutes and the rain eases off!',
      'other': 'Rain should ease in about $minutes min.',
    });
    return '$_temp0';
  }

  @override
  String sayRainAt(String who, String time) {
    String _temp0 = intl.Intl.selectLogic(who, {
      'nori': 'Rain likely around $time… eat well before then.',
      'paige': 'Rain is likely around $time. I have made a note.',
      'puff': 'Rain is likely around $time, so set off early!',
      'other': 'Rain likely around $time.',
    });
    return '$_temp0';
  }

  @override
  String saySnowIn(String who, int minutes) {
    String _temp0 = intl.Intl.selectLogic(who, {
      'nori': 'Snow in about $minutes min… I want soup.',
      'paige': 'Snow begins in about $minutes minutes. Please prepare.',
      'puff': 'Snow in $minutes minutes! Look up!',
      'other': 'Snow in about $minutes min.',
    });
    return '$_temp0';
  }

  @override
  String saySnowStops(String who, int minutes) {
    String _temp0 = intl.Intl.selectLogic(who, {
      'nori': 'Snow stops in about $minutes min… one more soup, then.',
      'paige': 'The snow stops in about $minutes minutes. I checked twice.',
      'puff': 'Just $minutes more minutes and the snow stops!',
      'other': 'Snow should stop in about $minutes min.',
    });
    return '$_temp0';
  }

  @override
  String saySnowEases(String who, int minutes) {
    String _temp0 = intl.Intl.selectLogic(who, {
      'nori': 'Snow eases in about $minutes min… one more soup, then.',
      'paige': 'The snow eases in about $minutes minutes. I checked twice.',
      'puff': 'Just $minutes more minutes and the snow eases off!',
      'other': 'Snow should ease in about $minutes min.',
    });
    return '$_temp0';
  }

  @override
  String saySnowAt(String who, String time) {
    String _temp0 = intl.Intl.selectLogic(who, {
      'nori': 'Snow likely around $time… hotpot weather.',
      'paige': 'Snow is likely around $time. I have made a note.',
      'puff': 'Snow is likely around $time. I can’t wait!',
      'other': 'Snow likely around $time.',
    });
    return '$_temp0';
  }

  @override
  String sayClear(String who) {
    String _temp0 = intl.Intl.selectLogic(who, {
      'nori': 'It’s sunny out… best napping weather there is.',
      'paige': 'Clear. No real rain in the next 12 hours.',
      'puff': 'Clear skies! Go out and play!',
      'other': 'Clear. No real rain in the next 12 hours.',
    });
    return '$_temp0';
  }

  @override
  String sayClearNight(String who) {
    String _temp0 = intl.Intl.selectLogic(who, {
      'nori': 'A clear night… one last snack, then bed.',
      'paige': 'A clear night. No real rain in the next 12 hours.',
      'puff': 'A clear night! Look up at the stars!',
      'other': 'A clear night. No real rain in the next 12 hours.',
    });
    return '$_temp0';
  }

  @override
  String sayClouds(String who, String sky) {
    String _temp0 = intl.Intl.selectLogic(who, {
      'nori': '$sky, no real rain… a good day to do nothing.',
      'paige': '$sky. No real rain in the next 12 hours.',
      'puff': '$sky, but no real rain to spoil it!',
      'other': '$sky. No real rain in the next 12 hours.',
    });
    return '$_temp0';
  }

  @override
  String sayFog(String who) {
    String _temp0 = intl.Intl.selectLogic(who, {
      'nori': 'Fog… like someone just opened a steamer.',
      'paige': 'Fog. You can’t see far, so take care.',
      'puff': 'Fog! It’s like walking inside a cloud!',
      'other': 'Foggy.',
    });
    return '$_temp0';
  }

  @override
  String sayRaining(String who, String sky) {
    String _temp0 = intl.Intl.selectLogic(who, {
      'nori': '$sky for a while yet… so I’ll eat for a while yet.',
      'paige': '$sky. It looks set to continue for a while.',
      'puff': '$sky for a while yet. Puddle time!',
      'other': '$sky for a while yet.',
    });
    return '$_temp0';
  }

  @override
  String saySnowing(String who, String sky) {
    String _temp0 = intl.Intl.selectLogic(who, {
      'nori': '$sky for a while yet… it looks like sugar.',
      'paige': '$sky. It looks set to continue for a while.',
      'puff': '$sky for a while yet. Look outside!',
      'other': '$sky for a while yet.',
    });
    return '$_temp0';
  }

  @override
  String sayThunder(String who) {
    String _temp0 = intl.Intl.selectLogic(who, {
      'nori': 'Thunder… stay in. I’ll be under the desk.',
      'paige': 'Thunderstorm. Please stay indoors, away from open ground.',
      'puff': 'Thunder! Stay in until it passes!',
      'other': 'Thunderstorm. Stay indoors if you can.',
    });
    return '$_temp0';
  }

  @override
  String sayWear(String who, String outfit) {
    String _temp0 = intl.Intl.selectLogic(who, {
      'nori': 'Wear $outfit, okay?',
      'paige': 'Please wear $outfit.',
      'puff': 'Grab $outfit and let’s go!',
      'other': 'Wear $outfit.',
    });
    return '$_temp0';
  }

  @override
  String sayWearUmbrella(String who, String outfit) {
    String _temp0 = intl.Intl.selectLogic(who, {
      'nori': 'Wear $outfit, and bring an umbrella, okay?',
      'paige': 'Please wear $outfit, and bring an umbrella.',
      'puff': 'Grab $outfit, your umbrella, and let’s go!',
      'other': 'Wear $outfit, and bring an umbrella.',
    });
    return '$_temp0';
  }

  @override
  String sayWearSunscreen(String who, String outfit) {
    String _temp0 = intl.Intl.selectLogic(who, {
      'nori': 'Wear $outfit, and sunscreen, okay?',
      'paige': 'Please wear $outfit, and sunscreen.',
      'puff': 'Grab $outfit, your sunscreen, and let’s go!',
      'other': 'Wear $outfit, and sunscreen.',
    });
    return '$_temp0';
  }

  @override
  String sayPeek(String who, String time, String sky, String temp) {
    String _temp0 = intl.Intl.selectLogic(who, {
      'nori': '$time: $sky, $temp… plenty of time to eat first.',
      'paige': 'At $time, expect $sky, $temp.',
      'puff': '$time will be $sky, $temp!',
      'other': '$time: $sky, $temp.',
    });
    return '$_temp0';
  }

  @override
  String sayDay(String who, String day, String sky, String low, String high) {
    String _temp0 = intl.Intl.selectLogic(who, {
      'nori': '$day: $sky, $low to $high… decided what to eat yet?',
      'paige': '$day: $sky, $low to $high.',
      'puff': '$day brings $sky, $low to $high!',
      'other': '$day: $sky, $low to $high.',
    });
    return '$_temp0';
  }

  @override
  String sayWait(String who) {
    String _temp0 = intl.Intl.selectLogic(who, {
      'nori': 'Hang on… I’m looking out of the window.',
      'paige': 'Reading the data. One moment.',
      'puff': 'I’ll fly up for a look. Back in a second!',
      'other': 'Loading the weather.',
    });
    return '$_temp0';
  }

  @override
  String sayFailed(String who) {
    String _temp0 = intl.Intl.selectLogic(who, {
      'nori': 'No signal… I’ll have a snack.',
      'paige': 'I couldn’t get the data. Please check your connection.',
      'puff': 'Oh no, the sky isn’t answering!',
      'other': 'Couldn’t load the weather.',
    });
    return '$_temp0';
  }

  @override
  String sayHello(String who) {
    String _temp0 = intl.Intl.selectLogic(who, {
      'nori': 'Hi, I’m Nori… whose weather shall we start with?',
      'paige': 'Hello, I’m Paige. Which city should I observe?',
      'puff': 'Hey, I’m Puff! Where are we going today?',
      'other': 'Whose weather would you like?',
    });
    return '$_temp0';
  }

  @override
  String sayPoked(String who, String n) {
    String _temp0 = intl.Intl.selectLogic(n, {
      '0': 'Ow… I nearly dropped my snack.',
      '1': 'Poking me won’t change the weather…',
      'other': 'Mm… once more and you owe me lunch.',
    });
    String _temp1 = intl.Intl.selectLogic(n, {
      '0': 'Please don’t poke the observer.',
      '1': 'My ribbon… one moment, please.',
      'other': 'Noted: poked again.',
    });
    String _temp2 = intl.Intl.selectLogic(n, {
      '0': 'Whoa! You made me jump!',
      '1': 'Hee hee, that tickles!',
      'other': 'Do that again and I’ll fly away!',
    });
    String _temp3 = intl.Intl.selectLogic(who, {
      'nori': '$_temp0',
      'paige': '$_temp1',
      'puff': '$_temp2',
      'other': '',
    });
    return '$_temp3';
  }

  @override
  String warmerThanYesterday(String degrees) {
    return '$degrees warmer than this time yesterday.';
  }

  @override
  String colderThanYesterday(String degrees) {
    return '$degrees colder than this time yesterday.';
  }

  @override
  String get sameAsYesterday => 'About the same as yesterday.';

  @override
  String hoursAhead(String hours) {
    return '${hours}h ahead of you';
  }

  @override
  String hoursBehind(String hours) {
    return '${hours}h behind you';
  }

  @override
  String get now => 'Now';

  @override
  String get today => 'Today';

  @override
  String get tomorrow => 'Tomorrow';

  @override
  String get next24Hours => 'Next 24 hours';

  @override
  String get dragHint => 'Drag to look ahead';

  @override
  String get nextDays => 'Next days';

  @override
  String factsNow(String temp, String low, String high) {
    return '$temp now, $low to $high today.';
  }

  @override
  String range(String low, String high) {
    return '$low to $high';
  }

  @override
  String get backToToday => 'Back to today';

  @override
  String get presenter => 'Presenter';

  @override
  String presenterIs(String name) {
    return 'Presented by $name';
  }

  @override
  String get presenterNext => 'Switch presenter';

  @override
  String get presenterNori => 'Nori';

  @override
  String get presenterPaige => 'Paige';

  @override
  String get presenterPuff => 'Puff';

  @override
  String get presenterNone => 'Words only';

  @override
  String get wearHeavyCoat => 'your heaviest coat, a hat and gloves';

  @override
  String get wearWinterCoat => 'a winter coat and scarf';

  @override
  String get wearCoat => 'a warm coat';

  @override
  String get wearJacket => 'a jacket or sweater';

  @override
  String get wearLayers => 'light layers';

  @override
  String get wearTshirt => 'a T-shirt';

  @override
  String get wearBreezy => 'your lightest clothes';

  @override
  String get outside => 'Best time outside';

  @override
  String get outsideNone => 'No two dry hours left in daylight';

  @override
  String outsideTomorrow(String range) {
    return 'Tomorrow, $range';
  }

  @override
  String get feelsLike => 'Feels like';

  @override
  String get feelsSame => 'Close to the real temperature';

  @override
  String get feelsWarmer => 'Warmer than it reads';

  @override
  String get feelsColder => 'Colder than it reads';

  @override
  String get wind => 'Wind';

  @override
  String gusts(String speed) {
    return 'Gusts $speed';
  }

  @override
  String get humidity => 'Humidity';

  @override
  String dewPoint(String temp) {
    return 'Dew point $temp';
  }

  @override
  String get uvIndex => 'UV index';

  @override
  String uvPeak(String value) {
    return 'Peaks at $value today';
  }

  @override
  String get sunset => 'Sunset';

  @override
  String get sunrise => 'Sunrise';

  @override
  String sunriseAt(String time) {
    return 'Sunrise $time';
  }

  @override
  String sunsetAt(String time) {
    return 'Sunset $time';
  }

  @override
  String get sunNever => 'No sunrise or sunset today';

  @override
  String get welcomeBody =>
      'Start with where you are, or any city in the world.';

  @override
  String get useMyLocation => 'Use my location';

  @override
  String get searchCity => 'Search for a city';

  @override
  String get myLocation => 'My location';

  @override
  String get locationDenied =>
      'Location is off for this app. Turn it on in Settings, or search for a city.';

  @override
  String get locationFailed =>
      'Couldn’t find your location. Try again, or search for a city.';

  @override
  String get openSettings => 'Open Settings';

  @override
  String get cancel => 'Cancel';

  @override
  String get cities => 'Cities';

  @override
  String get edit => 'Edit';

  @override
  String get done => 'Done';

  @override
  String get remove => 'Remove';

  @override
  String noResults(String query) {
    return 'No city matches “$query”. Check the spelling, or try its English name.';
  }

  @override
  String get searchFailed =>
      'Search needs a connection. Check it and try again.';

  @override
  String get citiesEmpty => 'Cities you add appear here.';

  @override
  String get loadFailedBody => 'Check your connection and try again.';

  @override
  String get retry => 'Try again';

  @override
  String updatedAt(String time) {
    return 'Updated $time';
  }

  @override
  String offlineSince(String time) {
    return 'Offline. Last updated $time';
  }

  @override
  String get settings => 'Settings';

  @override
  String get language => 'Language';

  @override
  String get languageSystem => 'Use system';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageChinese => '中文';

  @override
  String get originalLicences => 'Original licence documents';

  @override
  String get temperature => 'Temperature';

  @override
  String get clock => 'Time';

  @override
  String get clockSystem => 'System';

  @override
  String get clock12 => '12-hour';

  @override
  String get clock24 => '24-hour';

  @override
  String get about => 'About';

  @override
  String get projectSummary =>
      'Flutter Weather is a free, open-source personal project with no profit motive, ads or in-app purchases.';

  @override
  String get sourceCode => 'View source on GitHub';

  @override
  String get codeLicence => 'Code licence · MIT';

  @override
  String get licenceScope =>
      'The MIT licence covers original code the project has the right to license. You may modify, distribute and use that code commercially. Keep the copyright and permission notices. Third-party software and data have their own terms.';

  @override
  String get licenceLoadFailed => 'Could not read the licence file.';

  @override
  String get packageLicences => 'Third-party software licences';

  @override
  String get artworkHeading => 'Characters and artwork';

  @override
  String get artworkScope =>
      'The three presenters are unofficial fan adaptations. Their designs, animations, portraits and widget images are outside the MIT code licence. The respective owners retain their rights.';

  @override
  String get artworkCredits => 'Dafeiyu artwork and licences';

  @override
  String get paigeCredits => 'Claude artwork and credits';

  @override
  String get puffCredits => 'GPT artwork and credits';

  @override
  String get privacy =>
      'No account or tracking. You can search for a city without sharing your location. Forecast requests use coordinates rounded to two decimal places.';

  @override
  String get privacyPolicy => 'Privacy Policy';
}

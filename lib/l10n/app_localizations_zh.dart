// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => 'Flutter 天气';

  @override
  String get clear => '晴';

  @override
  String get partlyCloudy => '多云';

  @override
  String get cloudy => '阴';

  @override
  String get fog => '雾';

  @override
  String get drizzle => '毛毛雨';

  @override
  String get rain => '雨';

  @override
  String get heavyRain => '大雨';

  @override
  String get freezingRain => '冻雨';

  @override
  String get snow => '雪';

  @override
  String get heavySnow => '大雪';

  @override
  String get thunder => '雷雨';

  @override
  String sayRainIn(String who, int minutes) {
    String _temp0 = intl.Intl.selectLogic(who, {
      'nori': '大约 $minutes 分钟后下雨……趁现在先去买吃的。',
      'paige': '约 $minutes 分钟后开始下雨，请提前准备。',
      'puff': '再过 $minutes 分钟就要下雨啦！',
      'other': '大约 $minutes 分钟后有雨。',
    });
    return '$_temp0';
  }

  @override
  String sayRainStops(String who, int minutes) {
    String _temp0 = intl.Intl.selectLogic(who, {
      'nori': '雨还要下 $minutes 分钟才停……正好再吃一碗。',
      'paige': '雨约 $minutes 分钟后停。数据我核对过两遍。',
      'puff': '再等 $minutes 分钟，雨就停啦！',
      'other': '雨大约 $minutes 分钟后停。',
    });
    return '$_temp0';
  }

  @override
  String sayRainEases(String who, int minutes) {
    String _temp0 = intl.Intl.selectLogic(who, {
      'nori': '雨还要 $minutes 分钟才变小……正好再吃一碗。',
      'paige': '雨约 $minutes 分钟后变小。数据我核对过两遍。',
      'puff': '再等 $minutes 分钟，雨就变小啦！',
      'other': '雨大约 $minutes 分钟后变小。',
    });
    return '$_temp0';
  }

  @override
  String sayRainAt(String who, String time) {
    String _temp0 = intl.Intl.selectLogic(who, {
      'nori': '$time前后可能下雨……在那之前先吃饱。',
      'paige': '$time前后可能下雨，我已经记下了。',
      'puff': '$time前后可能下雨，早点出发吧！',
      'other': '$time前后可能有雨。',
    });
    return '$_temp0';
  }

  @override
  String saySnowIn(String who, int minutes) {
    String _temp0 = intl.Intl.selectLogic(who, {
      'nori': '大约 $minutes 分钟后下雪……想喝热汤。',
      'paige': '约 $minutes 分钟后开始下雪，请提前准备。',
      'puff': '再过 $minutes 分钟就要下雪啦！',
      'other': '大约 $minutes 分钟后下雪。',
    });
    return '$_temp0';
  }

  @override
  String saySnowStops(String who, int minutes) {
    String _temp0 = intl.Intl.selectLogic(who, {
      'nori': '雪还要下 $minutes 分钟才停……再来一碗热汤。',
      'paige': '雪约 $minutes 分钟后停。数据我核对过两遍。',
      'puff': '再等 $minutes 分钟，雪就停啦！',
      'other': '雪大约 $minutes 分钟后停。',
    });
    return '$_temp0';
  }

  @override
  String saySnowEases(String who, int minutes) {
    String _temp0 = intl.Intl.selectLogic(who, {
      'nori': '雪还要 $minutes 分钟才变小……再来一碗热汤。',
      'paige': '雪约 $minutes 分钟后变小。数据我核对过两遍。',
      'puff': '再等 $minutes 分钟，雪就变小啦！',
      'other': '雪大约 $minutes 分钟后变小。',
    });
    return '$_temp0';
  }

  @override
  String saySnowAt(String who, String time) {
    String _temp0 = intl.Intl.selectLogic(who, {
      'nori': '$time前后可能下雪……可以安排火锅了。',
      'paige': '$time前后可能下雪，我已经记下了。',
      'puff': '$time前后可能下雪，好期待！',
      'other': '$time前后可能下雪。',
    });
    return '$_temp0';
  }

  @override
  String sayClear(String who) {
    String _temp0 = intl.Intl.selectLogic(who, {
      'nori': '外面是晴天……晒着太阳最好睡。',
      'paige': '晴。未来 12 小时没有明显的雨。',
      'puff': '是大晴天！快出去玩！',
      'other': '晴，未来 12 小时没有明显的雨。',
    });
    return '$_temp0';
  }

  @override
  String sayClearNight(String who) {
    String _temp0 = intl.Intl.selectLogic(who, {
      'nori': '夜里很晴……吃完夜宵就睡。',
      'paige': '夜空晴朗。未来 12 小时没有明显的雨。',
      'puff': '天很晴，抬头看看星星吧！',
      'other': '夜空晴朗，未来 12 小时没有明显的雨。',
    });
    return '$_temp0';
  }

  @override
  String sayClouds(String who, String sky) {
    String _temp0 = intl.Intl.selectLogic(who, {
      'nori': '$sky，也没什么雨……适合摸鱼。',
      'paige': '$sky。未来 12 小时没有明显的雨。',
      'puff': '$sky，不过没什么雨来捣乱！',
      'other': '$sky，未来 12 小时没有明显的雨。',
    });
    return '$_temp0';
  }

  @override
  String sayFog(String who) {
    String _temp0 = intl.Intl.selectLogic(who, {
      'nori': '起雾了……像刚掀开的蒸笼。',
      'paige': '有雾，看不远，出行请留意。',
      'puff': '起雾啦，像走进云里一样！',
      'other': '有雾。',
    });
    return '$_temp0';
  }

  @override
  String sayRaining(String who, String sky) {
    String _temp0 = intl.Intl.selectLogic(who, {
      'nori': '$sky还会下一阵……那就再吃一会儿。',
      'paige': '$sky，看起来还会下一阵。',
      'puff': '$sky还会下一阵，踩水坑的时候到了！',
      'other': '$sky，还会下一阵。',
    });
    return '$_temp0';
  }

  @override
  String saySnowing(String who, String sky) {
    String _temp0 = intl.Intl.selectLogic(who, {
      'nori': '$sky还会下一阵……外面像撒了糖。',
      'paige': '$sky，看起来还会下一阵。',
      'puff': '$sky还会下一阵，快看外面！',
      'other': '$sky，还会下一阵。',
    });
    return '$_temp0';
  }

  @override
  String sayThunder(String who) {
    String _temp0 = intl.Intl.selectLogic(who, {
      'nori': '在打雷……先待在屋里，我躲桌子底下。',
      'paige': '有雷雨。请待在室内，远离空旷的地方。',
      'puff': '打雷啦！先别出门，等它过去！',
      'other': '有雷雨，请尽量待在室内。',
    });
    return '$_temp0';
  }

  @override
  String sayWear(String who, String outfit) {
    String _temp0 = intl.Intl.selectLogic(who, {
      'nori': '出门穿$outfit喔。',
      'paige': '请穿$outfit。',
      'puff': '穿上$outfit，出发！',
      'other': '适合穿$outfit。',
    });
    return '$_temp0';
  }

  @override
  String sayWearUmbrella(String who, String outfit) {
    String _temp0 = intl.Intl.selectLogic(who, {
      'nori': '出门穿$outfit，带伞喔。',
      'paige': '请穿$outfit，伞也要带。',
      'puff': '穿上$outfit，拿好伞，出发！',
      'other': '适合穿$outfit，带伞。',
    });
    return '$_temp0';
  }

  @override
  String sayWearSunscreen(String who, String outfit) {
    String _temp0 = intl.Intl.selectLogic(who, {
      'nori': '出门穿$outfit，记得防晒喔。',
      'paige': '请穿$outfit，并做好防晒。',
      'puff': '穿上$outfit，涂好防晒，出发！',
      'other': '适合穿$outfit，注意防晒。',
    });
    return '$_temp0';
  }

  @override
  String sayPeek(String who, String time, String sky, String temp) {
    String _temp0 = intl.Intl.selectLogic(who, {
      'nori': '到$time，$sky，$temp……还早，先吃点东西。',
      'paige': '$time，预计$sky，$temp。',
      'puff': '$time会是$sky，$temp！',
      'other': '$time，$sky，$temp。',
    });
    return '$_temp0';
  }

  @override
  String sayDay(String who, String day, String sky, String low, String high) {
    String _temp0 = intl.Intl.selectLogic(who, {
      'nori': '$day$sky，$low 到 $high……想好吃什么了吗？',
      'paige': '$day：$sky，$low 到 $high。',
      'puff': '$day是$sky，$low 到 $high！',
      'other': '$day，$sky，$low 到 $high。',
    });
    return '$_temp0';
  }

  @override
  String sayWait(String who) {
    String _temp0 = intl.Intl.selectLogic(who, {
      'nori': '等我一下……我去看看窗外。',
      'paige': '正在读取数据，请稍候。',
      'puff': '我飞上去看一眼，马上回来！',
      'other': '正在加载天气。',
    });
    return '$_temp0';
  }

  @override
  String sayFailed(String who) {
    String _temp0 = intl.Intl.selectLogic(who, {
      'nori': '信号断了……我先吃点东西。',
      'paige': '没能取到数据，请检查网络。',
      'puff': '呜，联系不上天空！',
      'other': '没能加载天气。',
    });
    return '$_temp0';
  }

  @override
  String sayHello(String who) {
    String _temp0 = intl.Intl.selectLogic(who, {
      'nori': '你好，我是阿浪……先从哪里的天气说起？',
      'paige': '你好，我是小笺。请告诉我要观测哪座城市。',
      'puff': '嗨，我是云团！今天去哪里？',
      'other': '想看哪里的天气？',
    });
    return '$_temp0';
  }

  @override
  String sayPoked(String who, String n) {
    String _temp0 = intl.Intl.selectLogic(n, {
      '0': '哎哟……点心差点掉了。',
      '1': '戳我，天气也不会变喔……',
      'other': '唔……再戳就要请我吃饭了。',
    });
    String _temp1 = intl.Intl.selectLogic(n, {
      '0': '请不要戳观测员。',
      '1': '发带歪了……请稍等。',
      'other': '已记录：又被戳了一次。',
    });
    String _temp2 = intl.Intl.selectLogic(n, {
      '0': '哇！吓我一跳！',
      '1': '嘿嘿，好痒！',
      'other': '再戳我就飞走啦！',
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
    return '比昨天这时候高 $degrees。';
  }

  @override
  String colderThanYesterday(String degrees) {
    return '比昨天这时候低 $degrees。';
  }

  @override
  String get sameAsYesterday => '和昨天差不多。';

  @override
  String hoursAhead(String hours) {
    return '比你早 $hours 小时';
  }

  @override
  String hoursBehind(String hours) {
    return '比你晚 $hours 小时';
  }

  @override
  String get now => '现在';

  @override
  String get today => '今天';

  @override
  String get tomorrow => '明天';

  @override
  String get next24Hours => '未来 24 小时';

  @override
  String get dragHint => '拖动查看稍后的天气';

  @override
  String get nextDays => '未来几天';

  @override
  String factsNow(String temp, String low, String high) {
    return '现在 $temp，今天 $low 到 $high。';
  }

  @override
  String range(String low, String high) {
    return '$low 到 $high';
  }

  @override
  String get backToToday => '回到今天';

  @override
  String get presenter => '播报员';

  @override
  String presenterIs(String name) {
    return '播报员 $name';
  }

  @override
  String get presenterNext => '换一位播报员';

  @override
  String get presenterNori => '阿浪';

  @override
  String get presenterPaige => '小笺';

  @override
  String get presenterPuff => '云团';

  @override
  String get presenterNone => '只看文字';

  @override
  String get wearHeavyCoat => '最厚的外套，戴上帽子手套';

  @override
  String get wearWinterCoat => '羽绒服，围上围巾';

  @override
  String get wearCoat => '厚外套';

  @override
  String get wearJacket => '夹克或毛衣';

  @override
  String get wearLayers => '薄外套';

  @override
  String get wearTshirt => '短袖';

  @override
  String get wearBreezy => '最轻薄的衣服';

  @override
  String get outside => '最适合出门';

  @override
  String get outsideNone => '今天白天没有连续两小时不下雨';

  @override
  String outsideTomorrow(String range) {
    return '明天 $range';
  }

  @override
  String get feelsLike => '体感';

  @override
  String get feelsSame => '和实际温度接近';

  @override
  String get feelsWarmer => '比实际温度热一些';

  @override
  String get feelsColder => '比实际温度冷一些';

  @override
  String get wind => '风';

  @override
  String gusts(String speed) {
    return '阵风 $speed';
  }

  @override
  String get humidity => '湿度';

  @override
  String dewPoint(String temp) {
    return '露点 $temp';
  }

  @override
  String get uvIndex => '紫外线';

  @override
  String uvPeak(String value) {
    return '今天最高 $value';
  }

  @override
  String get sunset => '日落';

  @override
  String get sunrise => '日出';

  @override
  String sunriseAt(String time) {
    return '日出 $time';
  }

  @override
  String sunsetAt(String time) {
    return '日落 $time';
  }

  @override
  String get sunNever => '今天没有日出日落';

  @override
  String get welcomeBody => '从你所在的地方开始，或者选世界上任何一座城市。';

  @override
  String get useMyLocation => '使用我的位置';

  @override
  String get searchCity => '搜索城市';

  @override
  String get myLocation => '我的位置';

  @override
  String get locationDenied => '本应用的定位已关闭。可以在“设置”里打开，或者直接搜索城市。';

  @override
  String get locationFailed => '没能获取你的位置。请重试，或者直接搜索城市。';

  @override
  String get openSettings => '打开设置';

  @override
  String get cancel => '取消';

  @override
  String get cities => '城市';

  @override
  String get edit => '编辑';

  @override
  String get done => '完成';

  @override
  String get remove => '移除';

  @override
  String noResults(String query) {
    return '没有找到“$query”。可以试试英文名。';
  }

  @override
  String get searchFailed => '搜索需要联网。请检查网络后重试。';

  @override
  String get citiesEmpty => '添加的城市会显示在这里。';

  @override
  String get loadFailedBody => '请检查网络后重试。';

  @override
  String get retry => '重试';

  @override
  String updatedAt(String time) {
    return '更新于 $time';
  }

  @override
  String offlineSince(String time) {
    return '已离线，上次更新于 $time';
  }

  @override
  String get settings => '设置';

  @override
  String get language => '语言';

  @override
  String get languageSystem => '跟随系统';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageChinese => '中文';

  @override
  String get originalLicences => '许可文件原文';

  @override
  String get temperature => '温度';

  @override
  String get clock => '时间';

  @override
  String get clockSystem => '跟随系统';

  @override
  String get clock12 => '12 小时制';

  @override
  String get clock24 => '24 小时制';

  @override
  String get about => '关于';

  @override
  String get projectSummary => 'Flutter 天气是个人开发的免费开源项目，不以盈利为目的，无广告和内购。';

  @override
  String get sourceCode => '在 GitHub 查看源码';

  @override
  String get codeLicence => '代码许可 · MIT';

  @override
  String get licenceScope =>
      '本项目有权授权的原创代码采用 MIT 许可，允许修改、分发和商用。请保留版权及许可声明。第三方软件与数据遵循各自条款。';

  @override
  String get licenceLoadFailed => '无法读取许可文件。';

  @override
  String get packageLicences => '第三方软件许可';

  @override
  String get artworkHeading => '角色与美术';

  @override
  String get artworkScope =>
      '三位播报员均为非官方同人改编。角色设计、动画、头像和小组件图片不在代码的 MIT 许可范围内。相关权利归各自权利人所有。';

  @override
  String get artworkCredits => '大肥鱼 · 署名与许可';

  @override
  String get paigeCredits => 'Claude 娘 · 署名与说明';

  @override
  String get puffCredits => 'GPT 娘 · 署名与说明';

  @override
  String get privacy => '无需账号，不追踪用户。不开启定位也能搜索城市。查询天气时，经纬度会四舍五入到小数点后两位。';

  @override
  String get privacyPolicy => '隐私政策';
}

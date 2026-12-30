part of 'presenter_art.dart';

final _puffFringe = svg(
  'M51 117B42 104 41 88 46 71 57 56 73 45 92 40 112 41 130 47 145 58 155 73 '
  '159 90 157 105 150 118C145 111 141 103 140 93C137 99 133 102 128 104'
  'C129 95 126 87 121 80C119 88 114 94 107 97C109 89 108 82 104 76'
  'C100 86 93 93 84 96C87 89 87 83 85 78C81 88 76 96 69 101'
  'C67 98 65 95 64 91C62 102 58 111 51 117Z',
);

// Puff: hair like an evening cloud, a small dragon's horns. Always leaving.
void _puff(Canvas c, Mood mood, Mood face, double open, bool talking) {
  const ink = Color(0xFF6A5FA8);
  const dark = Color(0xFF372A72);
  const hair = Color(0xFFFFFFFF);
  const hairMid = Color(0xFFFFF0F6);
  const hairLow = Color(0xFFFFBFD6);
  const curl = Color(0xFFDB9CC0);
  const coat = Color(0xFFA9A3F2);
  const coatLow = Color(0xFF6D66CF);
  const shade = Color(0x40372A72);
  const lace = Color(0xFFFFFFFF);
  const laceLow = Color(0xFFDFDDFB);
  const fold = Color(0xFFB3ADE6);
  const teal = Color(0xFF8BE3D0);
  const tealLow = Color(0xFF3FAE9C);
  const tealInk = Color(0xFF1F6B62);
  const gold = Color(0xFFFFE08A);
  const goldLow = Color(0xFFEFA93F);
  const goldInk = Color(0xFF9A6320);

  if (mood == Mood.rain) {
    _umbrella(c, const Offset(176, 160), tealInk, teal, tealLow);
  }

  _body(c, () {
    // A tail with a tuft of cloud.
    c.shape(
      svg(
        'M74 204C52 212 34 204 32 186C31 178 34 172 38 168L46 174'
        'C42 180 42 188 48 192C56 197 66 194 76 188Z',
      ),
      coat,
      coatLow,
      ink,
    );
    c.strand('M38 180C38 190 44 199 56 201', gold, 3);
    c.shape(
      svg('M46 176B37 180 28 176 23 168 25 158 34 154 43 156 50 164Z'),
      hair,
      hairLow,
      ink,
    );
    c.strand('M32 172C28 166 34 160 39 164C42 167 38 171 36 168', curl, 1.2);
  });

  _head(c, () {
    // Cloud bunches at the sides.
    for (final flip in const [false, true]) {
      void bunch() {
        final cloud = svg(
          'M48 101B37 111 22 109 11 99 7 84 13 70 25 61 40 62 50 74Z',
        );
        c.shape(cloud, hair, hairLow, ink);
        c.strand(
          'M27 93C17 89 19 76 29 75C38 75 40 86 32 88C27 89 25 83 29 82'
          'M16 80C16 74 20 70 25 69M34 104C40 103 44 98 45 93',
          curl,
          1.3,
        );
      }

      flip ? _mirrored(c, bunch) : bunch();
    }
    // Hair behind the neck.
    c.shape(
      svg(
        'M154 88B162 104 159 120 149 132 136 141L64 141B51 132 41 120 38 104 46 88Z',
      ),
      hairMid,
      hairLow,
      ink,
    );
  });

  _body(c, () {
    for (final flip in const [false, true]) {
      void leg() {
        c.shape(svg('M82 202H95V218H82Z'), _skinShade, _skin, ink, 1);
        c.shape(
          svg(
            'M79 212H96.6C96 217 97 221 98 225C98 231 74 231 74 225'
            'C75 221 79 218 79 212Z',
          ),
          coat,
          coatLow,
          ink,
        );
        c.shape(
          svg(
            'M96 217B90.6 219 84.6 219 79 217 78 212 82 209.6 88 208.6 94 209.6 97.6 212Z',
          ),
          hair,
          laceLow,
          ink,
          0.9,
        );
        c.oval(79.6, 224, 2.2, 1.5, const Color(0xB3FFFFFF));
      }

      flip ? _mirrored(c, leg) : leg();
    }

    // Skirts like two rows of cloud, then the travelling cape.
    c.shape(
      svg(
        'M152 194B150 203 142 209 131 212.6 119 214.6 107 215.4 93 215.4 '
        '81 214.6 69 212.6 58 209 50 203 48 194Z',
      ),
      const Color(0xFFFFE3EE),
      lace,
      ink,
    );
    c.strand(
      'M141 201L142 208M131 203L132 212M119 204V214M107 205V215M93 205V215'
      'M81 204V214M69 203L68 212M59 201L58 208',
      curl,
      1,
    );
    c.shape(
      svg(
        'M146 184B147 194 138 200 126 203.6 113 205.4 100 206 87 205.4 74 203.6 '
        '62 200 53 194 54 184Z',
      ),
      laceLow,
      lace,
      ink,
    );
    c.strand(
      'M137 191L138 199M126 193L126.6 203M113 194V205M100 195V205.6'
      'M87 194V205M74 193L73.4 203M63 191L62 199',
      fold,
      1,
    );

    // The far arm: waving, or holding the umbrella.
    c.save();
    c.shape(
      svg('M122 150C142 160 162 152 172 139L193 151C187 176 160 194 128 186Z'),
      coat,
      coatLow,
      ink,
    );
    c.strand('M138 180C156 180 174 172 183 158', shade, 3);
    c.translate(18, -6);
    c.shape(
      svg(
        'M155 149B156 143 161.6 142 167 143.4 173 146.6 176.6 151.6 174.4 157.4 169.6 159Z',
      ),
      lace,
      laceLow,
      ink,
    );
    if (mood == Mood.rain) {
      _hand(c, 170, 143, ink, 5.8);
    } else {
      c.shape(
        svg(
          'M163 145C160 141 160 137 162.4 135C160.6 129.6 162 126 164.4 126.4'
          'C166.4 126.8 167 129.4 167.6 131.6C168 127.4 169.4 124.4 171.8 124.8'
          'C174.2 125.2 174 129 173.4 132C175 128.8 177.6 127.4 179.2 129'
          'C180.8 130.8 178.4 134 177.2 136C179.6 135.4 181.6 136.8 180.6 138.8'
          'C178.6 141.6 175.6 141.8 174 145.4C172 149.4 166 149 163 145Z',
        ),
        _skin,
        _skinLow,
        ink,
      );
    }
    c.restore();

    final cape = svg(
      'M78 138C64 146 54 164 50 184C66 193 134 193 150 184C146 164 136 146 122 138Z',
    );
    c.shape(cape, coat, coatLow, ink);
    c.within(cape, () {
      c.fill('M122 138C134 154 138 174 134 196H158V138Z', shade);
      c.line('M46 178C66 188 134 188 154 178', gold, 1.8);
      c.strand('M58 174C61 164 66 156 73 151', const Color(0x99FFFFFF), 2.6);
    });
    c.strand('M100 160C100.6 170 100.6 180 100 190', ink, 1.2);
    for (final (x, y) in const [(108.0, 172.0), (92.0, 172.0)]) {
      c.save();
      c.translate(x, y);
      c.scale(0.52);
      c.shape(_star, gold, goldLow, goldInk, 1.6);
      c.restore();
    }
    // The near arm, on her hip.
    c.shape(
      svg(
        'M72 152C58 158 48 170 52 180C56 188 66 190 74 187L72 175C68 174 68 172 74 166Z',
      ),
      coat,
      coatLow,
      ink,
    );
    c.strand('M55 176C57 168 62 162 69 158', const Color(0x99FFFFFF), 2.2);
    c.shape(
      svg('M71 173B76.6 175 78 179.4 77.6 184.6 73 189Z'),
      lace,
      laceLow,
      ink,
    );
    _hand(c, 79, 181.4, ink, 4.8);
  });

  _head(c, () {
    // Horns, no longer than a thumb.
    for (final flip in const [false, true]) {
      void horn() {
        final shape = svg('M62 54C54 47 51 37 57 27C60 34 66 38 76 42Z');
        c.shape(shape, gold, goldLow, goldInk);
        c.within(shape, () {
          c.strand(
            'M53 38C57 38 60 36 62 33M56 46C62 46 67 43 70 38',
            goldInk.withValues(alpha: 0.75),
            1.2,
          );
        });
      }

      flip ? _mirrored(c, horn) : horn();
    }

    // The face.
    _face(c, ink, _puffFringe);
    _cheeks(c);
    _eyes(c, face, open, const (
      dark: Color(0xFF4B369E),
      mid: Color(0xFF9C6FE0),
      light: Color(0xFFFFC4E4),
    ), dark);
    if (face == Mood.alarmed) {
      _yelp(c, dark);
    } else if (face == Mood.sleepy && !talking) {
      c.strand('M95 126C97.4 129 102.6 129 105 126', dark, 1.6);
    } else {
      _smile(c, dark, size: talking ? 0.6 : 0.8, y: 123.4);
      c.shape(
        svg('M102 124.4L105.4 124L104.2 127.6Z'),
        _white,
        _white,
        dark,
        0.7,
      );
    }

    // Short locks beside the face.
    for (final flip in const [false, true]) {
      void lock() {
        final shape = svg(
          'M56 84C46 112 50 126 46 136C44 143 47 149 53 151C52 145 55 142 59 137'
          'C64 129 62.6 112 62 84Z',
        );
        c.shape(shape, hairMid, hairLow, ink);
        c.strand('M55.4 112C53 122 56 130 51 140', curl, 1.1);
      }

      flip ? _mirrored(c, lock) : lock();
    }

    // The front of the cloud.
    final box = _puffFringe.getBounds();
    c.drawPath(
      _puffFringe,
      Paint()
        ..shader = ui.Gradient.linear(
          box.topCenter,
          box.bottomCenter,
          const [hair, hair, hairLow],
          const [0, 0.55, 1],
        ),
    );
    c.drawPath(_puffFringe, Vector.pen(ink, 1.05));
    c.within(_puffFringe, () {
      c.fill(
        'M40 84C58 66 78 60 100 60S142 66 160 84C154 80 149 81 145 84'
        'C141 77 136 77 132 81C128 73 122 73 118 77C113 70 107 71 103 75'
        'C98 70 92 71 88 76C84 72 79 74 76 79C71 76 67 78 64 83'
        'C60 80 56 81 52 86Z',
        const Color(0x66C9DCFF),
      );
      c.strand(
        'M101 44C97 56 90 66 85.6 79M101 44C105 54 106 64 104.4 77'
        'M108 44C116 54 121 66 121.4 81M92 44C78 54 68 72 64 92'
        'M118 46C132 58 139 74 140 94',
        const Color(0xFFA89BD0),
        1.1,
      );
      c.strand(
        'M60 66C64 58 74 57 75 64C75 69 68 69 69 65'
        'M136 60C143 58 150 64 147 70C144 74 139 71 142 67'
        'M48 88C46 96 50 102 55 100M153 92C155 99 151 104 147 103',
        curl,
        1.3,
      );
    });
    // A curl that will not lie down.
    c.shape(
      svg(
        'M96 42C90 30 92 14 106 9C118 5 127 14 123 23C120 30 111 29 111 23'
        'C111 20 114 19 115 21C117 16 111 13 106 17C99 22 100 32 104 41Z',
      ),
      hair,
      hairLow,
      ink,
    );

    // Star ties for the bunches, where the earmuffs go in snow.
    for (final flip in [
      if (mood != Mood.snow) ...const [false, true],
    ]) {
      void tie() {
        c.save();
        c.translate(47, 88);
        c.rotate(-0.25);
        c.shape(_star, gold, goldLow, goldInk);
        c.restore();
      }

      flip ? _mirrored(c, tie) : tie();
    }
  });

  _body(c, () => _scarf(c, tealInk, teal, tealLow));

  _head(c, () {
    switch (mood) {
      case Mood.snow:
        for (final flip in const [false, true]) {
          void muff() {
            c.shape(
              svg(
                'M62 98B60 108 51 114 41 111 35 102 36 91 44 84 54 86 62 98Z',
              ),
              const Color(0xFFFFE1EE),
              const Color(0xFFF792BB),
              const Color(0xFFA34A70),
            );
          }

          flip ? _mirrored(c, muff) : muff();
        }
      case Mood.hot:
        // Sunglasses, pushed up.
        for (final flip in const [false, true]) {
          void glass() {
            c.shape(
              svg(
                'M64 60C74 55 88 54 97 56C98 66 94 74 84 75C74 76 66 70 64 60Z',
              ),
              dark,
              const Color(0xFF8E6FE0),
              dark,
              1.6,
            );
            c.strand('M71 64L78 58M75 68L85 58', const Color(0xB3FFFFFF), 1.8);
          }

          flip ? _mirrored(c, glass) : glass();
        }
        c.strand('M94 58C98 56 102 56 106 58', dark, 3);
      default:
    }
  });
}

final _star = svg(
  'M0 -9C1.6 -9 2.6 -4 3.6 -3.2C5 -2.6 9 -3 9 -1.4C9 0.2 5.2 2 4.6 3.4'
  'C4.4 5 6.6 8 5.2 8.8C3.6 9.6 1.4 6.4 0 6.4S-3.6 9.6 -5.2 8.8'
  'C-6.6 8 -4.4 5 -4.6 3.4C-5.2 2 -9 0.2 -9 -1.4C-9 -3 -5 -2.6 -3.6 -3.2'
  'C-2.6 -4 -1.6 -9 0 -9Z',
);

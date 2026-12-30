part of 'presenter_art.dart';

final _paigeFringe = svg(
  'M55 124C45 92 48 34 100 34S155 92 145 124C141 114 139.4 103 139 92'
  'C138 99 135.6 103.6 131.6 107C131.6 96 128 84 120 73C121.4 83 120 91 115.6 97'
  'C114.4 87 111.6 79 107 72.6C104 82 96 90.6 85 95.4C89.6 89 92 83 93 77'
  'C87 85 79.6 90.6 71.6 94C75.4 88 77 83.6 77.6 79C73 88 70 98 66.4 105.6'
  'C63.4 101 62 96.6 61.4 91C60.6 103 58.6 114 55 124Z',
);

// Paige: an observer who writes everything down, twice, with a big pencil.
void _paige(Canvas c, Mood mood, Mood face, double open, bool talking) {
  const ink = Color(0xFF7A3F2B);
  const dark = Color(0xFF4E2414);
  const hair = Color(0xFFE58A55);
  const hairLow = Color(0xFFFFC98C);
  const back = Color(0xFFC0633A);
  const wool = Color(0xFF6FB39A);
  const woolLow = Color(0xFF3B7A67);
  const woolInk = Color(0xFF234B40);
  const cream = Color(0xFFFFFDF6);
  const creamLow = Color(0xFFF6E3CC);
  const fold = Color(0xFFDDBB9A);
  const gold = Color(0xFFFFDD8C);
  const goldLow = Color(0xFFEBA640);
  const goldInk = Color(0xFF94571C);

  if (mood == Mood.rain) {
    _umbrella(c, const Offset(165, 186), goldInk, gold, goldLow);
  }

  _head(c, () {
    // Long hair behind.
    final long = svg(
      'M47 88C43 46 68 24 100 24S157 46 153 88C156 104 164 112 163 126'
      'C162 137 171 143 168 156C162 158 157 156 153 153C151 161 145 166 136 167'
      'H64C55 166 49 161 47 153C43 156 38 158 32 156C29 143 38 137 37 126'
      'C36 112 44 104 47 88Z',
    );
    c.shape(long, hair, hairLow, ink);
    c.within(long, () {
      c.fill(
        'M62 90H138C150 120 146 160 140 190H60C54 160 50 120 62 90Z',
        back,
      );
      c.strand(
        'M49 100C45 114 42 122 43 132C43 142 37 147 36 154'
        'M151 100C155 114 158 122 157 132C157 142 163 147 164 154',
        ink,
        1,
      );
    });
  });

  _body(c, () {
    for (final flip in const [false, true]) {
      void leg() {
        c.shape(svg('M82 202H95V220H82Z'), cream, creamLow, ink, 1);
        c.shape(
          svg(
            'M79 218C84 221 92 221 96.6 218C97.4 221 98 223 98 225.6'
            'C98 231 74 231 74 225.6C74.4 222 77 220 79 218Z',
          ),
          const Color(0xFFB06A45),
          const Color(0xFF7F4329),
          dark,
        );
        c.oval(80, 224, 2.4, 1.4, const Color(0x99FFFFFF));
      }

      flip ? _mirrored(c, leg) : leg();
    }

    // A pleated skirt over a lace hem.
    c.shape(
      svg(
        'M152 203B147 210 138 214 128 216.5 117 218 106 218.8 94 218.8 83 218 '
        '72 216.5 62 214 53 210 48 203Z',
      ),
      creamLow,
      cream,
      ink,
    );
    c.strand(
      'M138 206L139 213M128 208L129 216M117 209V217.5M106 209.5V218'
      'M94 209.5V218M83 209V217.5M72 208L71 216M62 206L61 213',
      fold,
      1,
    );
    final skirt = svg(
      'M72 166C62 180 52 194 47 204C64 212 136 212 153 204C148 194 138 180 128 166Z',
    );
    c.shape(skirt, wool, woolLow, woolInk);
    c.within(skirt, () {
      c.fill(
        'M66 170L52 214H64L74 170ZM88 170L82 214H94L95 170ZM107 170L110 214H122'
        'L116 170ZM128 170L138 214H152L136 170Z',
        const Color(0x40234B40),
      );
      c.line('M44 197C66 206 134 206 156 197', gold, 1.8);
      c.line(
        'M44 192.6C66 201.6 134 201.6 156 192.6',
        const Color(0x99FFDD8C),
        0.9,
      );
    });

    // The cape, with lace showing under it.
    c.shape(
      svg(
        'M151 176B146 183 137 187 127 189.6 116 191 105 191.6 95 191.6 84 191 '
        '73 189.6 63 187 54 183 49 176Z',
      ),
      cream,
      creamLow,
      ink,
    );
    final cape = svg(
      'M78 138C62 146 50 162 46 178C64 188 136 188 154 178C150 162 138 146 122 138Z',
    );
    c.shape(cape, wool, woolLow, woolInk);
    c.within(cape, () {
      c.fill(
        'M122 138C136 152 142 170 140 190H160V138Z',
        const Color(0x40234B40),
      );
      c.line('M44 172C64 182 136 182 156 172', gold, 1.6);
      c.strand('M54 170C58 160 64 152 72 147', const Color(0x80FFFFFF), 2.6);
    });
    c.strand('M100 158C100.6 168 100.6 176 100 184', woolInk, 1.2);

    if (mood == Mood.snow) {
      _scarf(c, goldInk, gold, goldLow);
    } else {
      // A silk bow.
      c.shape(
        svg('M98 150L86 176L95 173L99 178L101 178L105 173L114 176L102 150Z'),
        gold,
        goldLow,
        goldInk,
      );
      c.shape(
        svg(
          'M100 149C90 138 75 139 74.6 149S89 161 100 152C111 161 125 159 '
          '125.4 149S110 138 100 149Z',
        ),
        gold,
        goldLow,
        goldInk,
      );
      c.strand(
        'M97 150C91 147 86 146 81 147M97 151C92 152 88 154 84 155'
        'M103 150C109 147 114 146 119 147M103 151C108 152 112 154 116 155',
        goldInk.withValues(alpha: 0.7),
        1,
      );
      c.shape(
        Path()..addOval(const Rect.fromLTRB(95.6, 145.6, 104.4, 155)),
        const Color(0xFFB8F0DA),
        const Color(0xFF3FA284),
        goldInk,
      );
      c.dot(98.6, 148.6, 1.3, _white);
    }

    // The notebook, open towards her.
    c.shape(
      svg('M52 172L78 177L101 171V201L78 208L52 202Z'),
      const Color(0xFFB87148),
      const Color(0xFF8A4A2C),
      dark,
    );
    c.shape(
      svg('M54.6 170C62 168 71 169 78 173.6V204C71 200 62 199 54.6 200Z'),
      cream,
      creamLow,
      ink,
      0.9,
    );
    c.shape(
      svg('M99 169C92 168 85 169 78 173.6V204C85 200 92 198.6 99 199Z'),
      cream,
      creamLow,
      ink,
      0.9,
    );
    c.strand(
      'M59 176C64 175 69 176 74 178.6M59 181C64 180 69 181 74 183.6'
      'M59 186C64 185 69 186 74 188.6M83 178C87 176 91 175 95 175.6'
      'M83 183C87 181 91 180 95 180.6',
      const Color(0xFFC9A283),
      1.1,
    );
    _note(c, mood);
    c.shape(
      svg('M53 166C43 174 41 188 48 196C52 200 60 199 63 194L61 179Z'),
      wool,
      woolLow,
      woolInk,
    );
    c.shape(
      svg('M57 199B53 195 51.6 190 53 184.6 58 181Z'),
      cream,
      creamLow,
      ink,
    );
    _hand(c, 60, 192, ink, 5.2);
  });

  _head(c, () {
    // The face.
    _face(c, ink, _paigeFringe);
    _cheeks(c, 0.85);
    _eyes(c, face, open, const (
      dark: Color(0xFF7A3B12),
      mid: Color(0xFFDE8E2C),
      light: Color(0xFFFFE795),
    ), dark);
    if (face == Mood.alarmed) {
      _yelp(c, dark);
    } else if (talking) {
      _smile(c, dark, size: 0.58, y: 125);
    } else if (face == Mood.happy) {
      c.strand('M94.6 125C97 129 103 129 105.4 125', dark, 1.8);
    } else {
      c.strand('M96 126C98 128 102 128 104 126', dark, 1.7);
    }
    _mirrored(c, () {
      // A loose lock on one side; the other is braided further down.
      final lock = svg(
        'M57 76C47 106 52 126 47 140C43 152 46 162 54 168C52 158 56 154 60 146'
        'C64 136 63.4 118 63 76Z',
      );
      c.shape(lock, hair, hairLow, ink);
      c.strand('M57.4 104C54 120 58 130 52 146C50 152 50 158 52 164', ink, 1);
      c.shape(
        svg(
          'M143 76C149 100 150.4 116 148.4 130C142 132 138 128 137.4 122C138.4 112 137.6 100 137 76Z',
        ),
        hair,
        hairLow,
        ink,
      );
    });
    c.shape(_paigeFringe, hair, const Color(0xFFF29F66), ink);
    c.within(_paigeFringe, () {
      c.fill(
        'M44 84C58 66 78 60 100 60S142 66 156 84C151 80 146 80 142.6 82'
        'C139 76 134.6 76.6 131 79.6C127.4 72.6 122 72 118 75.6'
        'C113 68.6 107 69.6 103 74C98 69 93 70 89 75C84.6 71.6 80 73.6 76.6 78'
        'C72.4 75.6 69 77.6 66 82C62 79.6 58 80.6 54.6 85Z',
        const Color(0x80FFE9C4),
      );
      c.strand(
        'M112 36C104 50 96 64 93 78M112 36C112 50 110 62 107 74'
        'M112 36C118 48 121 60 120.6 74M104 36C92 48 82 64 77.6 80'
        'M122 38C130 52 134 66 132.6 84M90 38C74 52 64 72 61.4 92'
        'M132 44C138 58 140 74 139 92',
        ink,
        1,
      );
      c.strand(
        'M106 56C100 70 92 82 87 92M128 62C132 76 132.6 90 131.6 102'
        'M84 62C76 72 70 82 67 96',
        const Color(0x407A3F2B),
        1.5,
      );
    });

    // Round glasses, over the hair as much as the eyes.
    for (final flip in const [false, true]) {
      void lens() {
        c.drawCircle(
          const Offset(79, 109.5),
          19,
          Paint()..color = const Color(0x0DFFFFFF),
        );
        c.drawCircle(const Offset(79, 109.5), 19, Vector.pen(goldInk, 2.2));
        c.drawCircle(const Offset(79, 109.5), 19, Vector.pen(goldLow, 1));
      }

      flip ? _mirrored(c, lens) : lens();
    }
    c.strand('M97.4 108C99 106.4 101 106.4 102.6 108', goldInk, 2.2);
    c.strand(
      'M66.4 99.4L72.4 94.2M109.4 99.4L115.4 94.2',
      const Color(0xE6FFFFFF),
      1.8,
    );

    _mirrored(c, () {
      // The braid.
      for (final (i, y) in const [131.0, 142.0, 152.4].indexed) {
        c.save();
        c.translate(144.6 - i * 0.7, y);
        c.scale(1 - i * 0.07);
        c.shape(
          svg(
            'M0 -8C9 -9 13 -2 9 4C6 8 2 8 0 10C-2 8 -6 8 -9 4C-13 -2 -9 -9 0 -8Z',
          ),
          Color.lerp(hair, hairLow, i / 5)!,
          Color.lerp(hair, hairLow, i / 5 + 0.3)!,
          ink,
        );
        c.strand(
          'M0 -7C5 -4 5 3 0 9M-7 -3C-5 2 -3 5 -1 7M7.4 -3C6.6 0 5 3 3 5',
          ink,
          1,
        );
        c.restore();
      }
      c.shape(
        svg('M138 164C136 173 139 180 144.4 184C149 179 150 171 148 163Z'),
        const Color(0xFFF7AE74),
        hairLow,
        ink,
      );
      c.save();
      c.translate(1, -12.6);
      c.shape(
        svg(
          'M142 174C136 168 130 169 130.4 174S137 180 142 176C147 180 153 179 '
          '153.4 174S148 168 142 174Z',
        ),
        gold,
        goldLow,
        goldInk,
        0.9,
      );
      c.restore();
    });

    // The beret, a little to one side.
    c.translate(100, 62);
    c.scale(0.97, 0.84);
    c.translate(-100, -62);
    final beret = svg(
      'M43 60C33 38 62 6 108 5C150 4 172 32 160 54C156 62 148 60 140 56'
      'C118 47 84 48 64 58C56 63 47 67 43 60Z',
    );
    c.shape(
      svg(
        'M106 8C104 0 108 -6 114 -7C117 -7 118 -3 115 -2C112 -1 112 4 113 8Z',
      ),
      wool,
      woolLow,
      woolInk,
    );
    c.shape(beret, const Color(0xFF8CCBB3), woolLow, woolInk, 1.2);
    c.within(beret, () {
      c.fill(
        'M162 20C160 42 146 48 120 46C92 44 66 50 42 66L70 70L170 66Z',
        const Color(0x40234B40),
      );
      c.strand('M56 42C64 26 82 16 100 13', const Color(0x99FFFFFF), 4);
    });
    // A pinned leaf.
    c.save();
    c.translate(66, 48);
    c.rotate(-0.5);
    c.shape(
      svg('M0 -11C6 -6 8 1 5 7C3 10 -3 10 -5 7C-8 1 -6 -6 0 -11Z'),
      gold,
      goldLow,
      goldInk,
    );
    c.strand('M0 -7V13M0 0L4 -3M0 4L4.4 1M0 0L-4 -3M0 4L-4.4 1', goldInk, 1);
    c.restore();
  });

  _body(c, () {
    c.translate(13, 0);
    // Her pencil, or whatever the weather calls for instead.
    if (mood == Mood.hot) {
      c.line('M163 196L166 160', goldInk, 4.6);
      c.line('M163 196L166 160', const Color(0xFFF0CE97), 2.8);
      final fan = svg(
        'M166 166C150 164 142 148 147 134C152 121 184 121 189 134'
        'C194 148 182 164 166 166Z',
      );
      c.shape(fan, cream, const Color(0xFFFFE3D0), goldInk);
      c.within(fan, () {
        c.dot(168, 142, 9, const Color(0xFFF58E6C));
        c.strand(
          'M140 156C150 150 156 158 166 153C176 148 182 156 194 151',
          const Color(0xFF7CC4D8),
          2.6,
        );
      });
    } else if (mood != Mood.rain) {
      c.shape(svg('M158 62H172V212H158Z'), gold, goldLow, goldInk);
      c.fill('M162.6 62H167V212H162.6Z', const Color(0x66FFFFFF));
      c.strand('M162.6 62V212M167.4 62V212', const Color(0x9994571C), 0.9);
      c.shape(
        svg(
          'M158 63L165 40L172 63C169.6 60 167.4 60 165 63C162.6 60 160.4 60 158 63Z',
        ),
        const Color(0xFFFFEBCB),
        const Color(0xFFF4CE9C),
        goldInk,
      );
      c.fill('M162.2 49.4L165 40L167.8 49.4C166 51 164 51 162.2 49.4Z', dark);
      c.shape(
        svg('M157.4 210H172.6V219H157.4Z'),
        const Color(0xFFDDE5EA),
        const Color(0xFFA9B7C0),
        goldInk,
      );
      c.shape(
        svg('M158 219H172V226C172 230 158 230 158 226Z'),
        const Color(0xFFFFB3B3),
        const Color(0xFFEF8488),
        goldInk,
      );
    }

    // The hand that holds it.
    c.shape(
      svg('M108 163C124 154 146 157 158 163L160 183C146 191 124 186 108 163Z'),
      wool,
      woolLow,
      woolInk,
    );
    c.shape(
      svg('M157 162B163 165 164.4 170 164.4 175.6 163 181 158 184.6Z'),
      cream,
      creamLow,
      ink,
    );
    _hand(c, 165, 173, ink, 5.6);
    c.strand(
      'M162.4 171.4H169.4M162.6 174.4H169.2',
      ink.withValues(alpha: 0.6),
      0.9,
    );
  });
}

/// What she has drawn on the page: the weather, of course.
void _note(Canvas c, Mood mood) {
  const sun = Color(0xFFF7B24E);
  const rain = Color(0xFF6FA8D8);
  void rays(int count, double from, double to, Color color) {
    for (var i = 0; i < count; i++) {
      final way = Offset.fromDirection(i * 2 * math.pi / count + math.pi / 2);
      c.drawLine(
        const Offset(89, 190) + way * from,
        const Offset(89, 190) + way * to,
        Vector.pen(color, 1),
      );
    }
  }

  switch (mood) {
    case Mood.rain || Mood.alarmed:
      c.fill(
        'M84 191C80.6 191 81 186.4 84.4 187C85 183 91 183 91.6 186.6'
        'C95.6 185.6 96.4 190.6 93 190.6Z',
        rain,
      );
      c.line('M85 193.4L84 196M89 193.4L88 196M93 193L92 195.6', rain, 1);
    case Mood.snow:
      rays(6, 0, 5.4, rain);
    case Mood.sleepy:
      c.fill(
        'M91 184.6C85 185 83 192 88 195C91 196.6 94 195 95 193'
        'C90.6 193.6 88.4 189 91 184.6Z',
        sun,
      );
    case Mood.calm || Mood.happy || Mood.hot:
      c.dot(89, 190, 3.2, sun);
      rays(8, 4.6, 6.2, sun);
  }
}

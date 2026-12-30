part of 'presenter_art.dart';

final _noriFringe = svg(
  'M58 120C50 92 58 42 100 42S150 92 142 120C139 112 137 102 136.5 91'
  'C135.5 97 133 101 129 104C129 96 126.5 87 123 78C122 85 119.5 90 115 93.5'
  'C115.5 87 114 80 111.5 73C110.5 82 107 90 101.5 95C102 88 101.5 80 100 72'
  'C98 82 94.5 90 89 94.5C89.8 88 89.3 82 88 76C86 83 83 88.5 78.5 92'
  'C78.8 87 78 82 77 78C75 88 73 97 69 104C66 100 64.5 96 63.8 91'
  'C63 102 61 112 58 120Z',
);
final _noriOpening = svg(
  'M50 98C48 62 70 41 100 41S152 62 150 98C149 124 131 143 100 143'
  'S51 124 50 98Z',
);

// Nori: a whale raincoat, a rice ball, and no hurry at all.
void _nori(Canvas c, Mood mood, Mood face, double open, bool talking) {
  const ink = Color(0xFF2C4477);
  const dark = Color(0xFF1B2C55);
  const coat = Color(0xFF74B0F0);
  const coatLow = Color(0xFF3F7CCB);
  const shade = Color(0x4D2A4F9A);
  const foam = Color(0xFFFFFFFF);
  const foamLow = Color(0xFFCFE3F8);
  const fold = Color(0xFF9DBFE4);
  const hair = Color(0xFF4465AE);
  const hairMid = Color(0xFF5E8FD0);
  const hairLow = Color(0xFF8BE3EC);
  const boot = Color(0xFFFFE08A);
  const bootLow = Color(0xFFF2B04A);
  const gold = Color(0xFFFFD369);

  _body(c, () {
    // The tail, up behind the coat.
    final tail = svg(
      'M132 198C152 206 167 196 169 177C158 177 149 168 149 157'
      'C160 157 169 161 174 168C177 160 185 155 196 156C196 168 188 177 179 179'
      'C178 205 156 221 130 211Z',
    );
    c.save();
    c.translate(130, -8);
    c.scale(1.36, 1.04); // Out past her hair.
    c.translate(-130, 0);
    c.shape(tail, coat, coatLow, ink);
    c.within(
      tail,
      () => c.fill('M132 206C156 214 172 200 174 178L190 176V224H132Z', shade),
    );
    c.strand('M174 168C174.5 172 174.5 175 173.5 180', ink, 1.1);
    c.restore();

    for (final flip in const [false, true]) {
      void leg() {
        c.shape(svg('M82 202H95V218H82Z'), _skinShade, _skin, ink, 1);
        c.shape(
          svg(
            'M79.5 213C84 211 92 211 96.5 213C95.5 218 97 221 98 225'
            'C98 231 74 231 74 225C75 221 79.5 219 79.5 213Z',
          ),
          boot,
          bootLow,
          const Color(0xFF9A6320),
        );
        c.strand('M80 217C85 219 91 219 96 217', const Color(0xFFC98428), 1.2);
        c.oval(79.5, 223, 2.4, 1.6, const Color(0xCCFFFFFF));
      }

      flip ? _mirrored(c, leg) : leg();
    }

    // Two rows of spray under the hem, then the coat.
    c.shape(
      svg(
        'M153 201B148 209 139 214 129 216.5 118 218.5 106 219.5 94 219.5 82 218.5 71 216.5 61 214 52 209 47 201Z',
      ),
      foamLow,
      foam,
      ink,
    );
    c.strand(
      'M139 204L140 213M129 206L130 215.5M118 207L118.5 217.5M106 208V218.5'
      'M94 208V218.5M82 207L81.5 217.5M71 206L70 215.5M61 204L60 213',
      fold,
      1,
    );
    c.shape(
      svg(
        'M154 195B150 202 143 206 134 208.5 124 210.5 113 211.5 100 212 87 211.5 76 210.5 66 208.5 57 206 50 202 46 195Z',
      ),
      foamLow,
      foam,
      ink,
    );
    c.strand(
      'M143 199L144 205M134 201L135 208M124 203L124.5 210M113 204V211M100 204V211'
      'M87 204V211M76 203L75.5 210M66 201L65 208M57 199L56 205',
      fold,
      1,
    );
    final body = svg(
      'M77 138C63 150 52 176 47 196C64 205 136 205 153 196C148 176 137 150 123 138Z',
    );
    c.shape(body, coat, coatLow, ink);
    c.within(body, () {
      c.fill('M124 138C132 160 134 186 129 210H160V138Z', shade);
      c.fill('M78 176C74 188 72 198 72 206H62C62 194 66 184 78 176Z', shade);
      // Waves around the hem.
      const wave =
          'M42 186Q49 179 56 186Q63 193 70 188Q77 183 84 190Q92 197 100 190'
          'Q108 183 116 190Q123 197 130 188Q137 180 144 186Q151 192 158 186';
      c.line(wave, foam, 2);
      c.save();
      c.translate(0, 5.5);
      c.line(wave, const Color(0x80FFFFFF), 1);
      c.restore();
    });
    c.strand('M100 150C100.6 168 100.6 186 100 202', ink, 1.2);
  });

  _head(c, () {
    // The hood.
    for (final flip in const [false, true]) {
      void fin() {
        final shape = svg(
          'M44 88C27 83 11 93 6 116C5 122 11 124.5 16.5 120.5'
          'C21 125.5 27 125.5 30 121.5C36 122 42 118 47 111Z',
        );
        c.shape(shape, coat, coatLow, ink);
        c.strand(
          'M16.5 120.5C20 116 22 112 23 107M30 121.5C32.5 118 34 114 34.5 109',
          ink,
          1,
        );
        c.strand('M14 106C18 98 24 94 32 92', const Color(0x99FFFFFF), 2.6);
      }

      flip ? _mirrored(c, fin) : fin();
    }
    void spout() => c.shape(
      svg(
        'M98 16C97 3 92 -7 82 -9C73 -11 66 -3 70 4C72 8.5 78.5 8 79 3.5'
        'C79 1.5 77 0.5 75.6 1.8C76 -3 83 -3 87 2C91 7 92.5 12 92.5 18Z',
      ),
      foam,
      const Color(0xFFA9DDF6),
      ink,
    );
    spout();
    c.save();
    c.translate(200, -4);
    c.scale(-1, 1.08);
    spout();
    c.restore();
    final hood = svg(
      'M37 104C30 54 58 12 100 12S170 54 163 104C161 130 144 152 100 152'
      'S39 130 37 104Z',
    );
    c.shape(hood, const Color(0xFF93C6F8), coatLow, ink, 1.2);
    c.within(hood, () {
      c.fill('M165 48C164 108 142 148 96 154L172 164V48Z', shade);
      c.strand('M50 50C57 34 72 23 90 19.5', const Color(0xB3FFFFFF), 4.6);
      c.dot(46.4, 58, 1.8, const Color(0xB3FFFFFF));
    });
    for (final flip in const [false, true]) {
      void eye() {
        c.oval(60, 46, 3.9, 5, dark);
        c.oval(61.4, 44, 1.5, 1.8, foam);
        c.oval(59, 48.6, 0.9, 1, const Color(0xCCFFFFFF));
        c.oval(52.6, 54.5, 4, 2, const Color(0xB3F79C98));
      }

      flip ? _mirrored(c, eye) : eye();
    }

    c.shape(
      _noriOpening,
      const Color(0xFF2B3F78),
      const Color(0xFF35549A),
      ink,
    );
    _face(c, ink, _noriFringe);
    _cheeks(c);
    _eyes(
      c,
      face,
      open * 0.9, // Never quite awake.
      const (
        dark: Color(0xFF1A4684),
        mid: Color(0xFF35A0D2),
        light: Color(0xFFA9F1F3),
      ),
      dark,
    );
    if (face == Mood.alarmed) {
      _yelp(c, dark);
    } else if (talking || face == Mood.happy) {
      _smile(c, dark, size: 0.7, y: 124);
    } else {
      c.strand('M94 124C94.8 128 99.6 128 100 124', dark, 1.7);
      c.strand('M100 124C100.4 128 105.2 128 106 124', dark, 1.7);
    }
    // A grain of rice, missed.
    c.shape(
      svg(
        'M112 128.4C113.5 126.2 117 127 117 129.4C116.4 132 112.4 132 112 128.4Z',
      ),
      foam,
      foam,
      const Color(0xFF9AA8BE),
      0.7,
    );

    void rim() {
      c.drawPath(
        _noriOpening,
        Paint()
          ..color = ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = 8.6,
      );
      c.drawPath(
        _noriOpening,
        Paint()
          ..shader = ui.Gradient.linear(
            const Offset(0, 40),
            const Offset(0, 142),
            const [foam, foamLow],
          )
          ..style = PaintingStyle.stroke
          ..strokeWidth = 6.5,
      );
    }

    rim();
    // Long locks that have come out of the hood.
    for (final flip in const [false, true]) {
      void lock() {
        final long = svg(
          'M55 94C47 112 53 122 47 133C41 143 30 147 32 159C34 169 45 171 50 165'
          'C45 163 44 157 49 153C54 158 52 163 57 167C65 162 68 152 65 143'
          'C69 134 66 126 64 118C62.6 110 62 104 61 94Z',
        );
        final box = long.getBounds();
        c.drawPath(
          long,
          Paint()
            ..shader = ui.Gradient.linear(
              box.topCenter,
              box.bottomCenter,
              const [hair, hairMid, hairLow],
              const [0, 0.45, 1],
            ),
        );
        c.drawPath(long, Vector.pen(ink, 1.05));
        c.strand(
          'M58 104C53 120 57 128 51 139C46 148 38 150 39 159'
          'M61.6 122C62 131 62 140 56 149',
          ink,
          1,
        );
        c.strand(
          'M52.6 120C53.6 129 49 137 44 145M59 126C60 135 58 141 54 148',
          const Color(0x99E2FBFF),
          1.8,
        );
      }

      flip ? _mirrored(c, lock) : lock();
    }
    c.shape(_noriFringe, hair, hairMid, ink);
    c.within(_noriFringe, () {
      c.fill(
        'M54 80C64 63 80 57 100 57S136 63 146 80C143 77 140 77 137.5 79'
        'C135 73 131 73 128.5 76C125 69 121 69 118 72.5C114 65.5 109 66 105.5 70'
        'C101 64.5 97 65 94 70C90 65.5 85.5 67 82 72C78.5 69 75 71 72.5 75'
        'C69 73 66 74.5 63.5 79C60.5 77 57 77.5 54 80Z',
        const Color(0x80B9E4FB),
      );
      c.strand(
        'M99 44C94 56 90 66 88.5 78M102 44C107 54 110 64 111 75'
        'M88 46C81 58 78 68 77.5 80M113 46C119 56 122 68 123 80'
        'M76 52C68 64 64 78 64 93M126 53C132 64 136 78 136 92'
        'M100 58C100.5 64 100.5 70 100 76',
        ink,
        1,
      );
      c.strand(
        'M94 60C91 70 88 80 84 88M106 60C107 72 106 80 104 88'
        'M70 74C69 84 68 92 67 98M130 74C131 84 131 90 130.4 98',
        const Color(0x402C4477),
        1.4,
      );
    });
    c.save();
    c.clipRect(const Rect.fromLTRB(0, 0, 200, 90), doAntiAlias: false);
    rim();
    c.restore();

    // A starfish clip.
    c.save();
    c.translate(131, 72);
    c.rotate(0.3);
    c.shape(
      svg(
        'M0 -9C1.6 -9 2.6 -4 3.6 -3.2C5 -2.6 9 -3 9 -1.4C9 0.2 5.2 2 4.6 3.4'
        'C4.4 5 6.6 8 5.2 8.8C3.6 9.6 1.4 6.4 0 6.4S-3.6 9.6 -5.2 8.8'
        'C-6.6 8 -4.4 5 -4.6 3.4C-5.2 2 -9 0.2 -9 -1.4C-9 -3 -5 -2.6 -3.6 -3.2'
        'C-2.6 -4 -1.6 -9 0 -9Z',
      ),
      const Color(0xFFFFE9A6),
      const Color(0xFFF7B24E),
      const Color(0xFF9A6320),
      0.9,
    );
    c.dot(0, 0, 1.1, foam);
    c.restore();
  });

  _body(c, () {
    if (mood == Mood.snow) {
      _scarf(
        c,
        const Color(0xFF9C4A3C),
        const Color(0xFFFFB79E),
        const Color(0xFFF08A74),
      );
    } else {
      // A lace collar and a drawstring bow.
      c.shape(
        svg(
          'M133 146B128 156 119 161 109.5 163.5 100 164 90.5 163.5 81 161 72 156 67 146C82 154 118 154 133 146Z',
        ),
        foam,
        foamLow,
        ink,
      );
      c.strand(
        'M100 154C92 162 88 168 87 174M100 154C108 162 112 168 113 174',
        ink,
        1.6,
      );
      c.shape(
        svg(
          'M100 153C92 144 80 145 79.5 152.5S91 162 100 156C109 162 120.5 160 '
          '120.5 152.5S108 144 100 153Z',
        ),
        const Color(0xFFFFE9A6),
        gold,
        const Color(0xFF9A6320),
      );
      c.strand(
        'M97 154C92 152 88 151 84 152M103 154C108 152 112 151 116 152',
        const Color(0xFFC98428),
        1,
      );
      c.shape(
        Path()..addOval(const Rect.fromLTRB(96.2, 150, 103.8, 158)),
        const Color(0xFFD9F6FF),
        const Color(0xFF6CC5E6),
        ink,
      );
      c.dot(98.8, 152.6, 1.1, foam);
    }

    // Something to eat, in both hands.
    if (mood == Mood.hot) {
      c.shape(
        svg('M97 186H103V200H97Z'),
        const Color(0xFFF7DFB6),
        const Color(0xFFDDB478),
        ink,
      );
      c.shape(
        svg(
          'M88.5 186V170C88.5 157 111.5 157 111.5 170V186C111.5 189 88.5 189 88.5 186Z',
        ),
        const Color(0xFFFFD3E2),
        const Color(0xFFF59ABD),
        const Color(0xFFA34A70),
      );
      c.strand('M95 169V182M105 169V182', const Color(0xE6FFFFFF), 2.2);
      c.shape(
        svg('M104 160C110 160 111.5 165 111.5 170C107 171 103 166 104 160Z'),
        _white,
        const Color(0xFFFFE3EC),
        const Color(0xFFA34A70),
        0.8,
      );
    } else {
      final ball = svg(
        'M84 187C82 175 92 162 100 162S118 175 116 187C115 192 85 192 84 187Z',
      );
      c.shape(ball, foam, const Color(0xFFE3EAF5), ink);
      c.within(ball, () {
        c.shape(
          svg('M92 178.5H108V194H92Z'),
          const Color(0xFF4A665A),
          const Color(0xFF2A3E36),
          ink,
          0.8,
        );
      });
      c.oval(93, 171, 2, 1, const Color(0xFFDCE4F0));
      c.oval(105, 169.6, 1.8, 0.9, const Color(0xFFDCE4F0));
    }
    for (final flip in const [false, true]) {
      void arm() {
        final sleeve = svg(
          'M74 153C62 158 57 173 62 184C67 192 78 192 86 188L84 175'
          'C79 176 77 172 81 163Z',
        );
        c.shape(sleeve, coat, coatLow, ink);
        c.strand('M64 176C65 168 68 162 73 158', const Color(0x99FFFFFF), 2.2);
        c.shape(
          svg('M83 173B88.5 175 90 179.5 90.5 184.5 89 189 83.5 191.5Z'),
          foam,
          foamLow,
          ink,
        );
        _hand(c, 91.4, 183, ink, 4.7);
      }

      flip ? _mirrored(c, arm) : arm();
    }
  });
}

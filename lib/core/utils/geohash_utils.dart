class GeoHashUtils {
  static const String _base32 = '0123456789bcdefghjkmnpqrstuvwxyz';

  static const Map<String, List<String>> _neighbors = {
    'right': [
      'bc01fg45238967deuvhjyznpkmstqrwx',
      'p0r21436x8zb9dcf5h7kjnmqesgutwvy',
    ],
    'left': [
      '238967debc01fg45kmstqrwxuvhjyznp',
      '14365h7k9dcfesgujnmqp0r2twvyx8zb',
    ],
    'top': [
      'p0r21436x8zb9dcf5h7kjnmqesgutwvy',
      'bc01fg45238967deuvhjyznpkmstqrwx',
    ],
    'bottom': [
      '14365h7k9dcfesgujnmqp0r2twvyx8zb',
      '238967debc01fg45kmstqrwxuvhjyznp',
    ],
  };

  static const Map<String, List<String>> _borders = {
    'right': ['bcfguvyz', 'prxz'],
    'left': ['0145hjnp', '028b'],
    'top': ['prxz', 'bcfguvyz'],
    'bottom': ['028b', '0145hjnp'],
  };

  static String encode(
    double latitude,
    double longitude, {
    int precision = 5,
  }) {
    var even = true;
    var bit = 0;
    var ch = 0;
    var latMin = -90.0;
    var latMax = 90.0;
    var lonMin = -180.0;
    var lonMax = 180.0;
    final buffer = StringBuffer();

    while (buffer.length < precision) {
      if (even) {
        final mid = (lonMin + lonMax) / 2;
        if (longitude >= mid) {
          ch |= 1 << (4 - bit);
          lonMin = mid;
        } else {
          lonMax = mid;
        }
      } else {
        final mid = (latMin + latMax) / 2;
        if (latitude >= mid) {
          ch |= 1 << (4 - bit);
          latMin = mid;
        } else {
          latMax = mid;
        }
      }

      even = !even;
      if (bit < 4) {
        bit++;
      } else {
        buffer.write(_base32[ch]);
        bit = 0;
        ch = 0;
      }
    }

    return buffer.toString();
  }

  static String _adjacent(String geohash, String direction) {
    final last = geohash[geohash.length - 1];
    var parent = geohash.substring(0, geohash.length - 1);
    final type = geohash.length % 2;

    if (_borders[direction]![type].contains(last) && parent.isNotEmpty) {
      parent = _adjacent(parent, direction);
    }

    final neighborIndex = _neighbors[direction]![type].indexOf(last);
    final nextChar = _base32[neighborIndex];
    return parent + nextChar;
  }

  static List<String> neighbors(String geohash) {
    final top = _adjacent(geohash, 'top');
    final bottom = _adjacent(geohash, 'bottom');
    final right = _adjacent(geohash, 'right');
    final left = _adjacent(geohash, 'left');

    return [
      top,
      bottom,
      right,
      left,
      _adjacent(top, 'left'),
      _adjacent(top, 'right'),
      _adjacent(bottom, 'left'),
      _adjacent(bottom, 'right'),
    ];
  }

  static List<String> neighborsWithSelf(String geohash) {
    final result = <String>{geohash, ...neighbors(geohash)};
    return result.toList();
  }
}

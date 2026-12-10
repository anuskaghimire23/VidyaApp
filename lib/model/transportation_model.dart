
class TransportationModel {
  final String? driverName;
  final String? helperName;
  final String? helperPhone;
  final List<BusStopModel> busStops;
  final bool isAssigned;

  TransportationModel({
    this.driverName,
    this.helperName,
    this.helperPhone,
    this.busStops = const [],
    this.isAssigned = false,
  });

  factory TransportationModel.fromResponses({
    required dynamic staffResponse,
    required dynamic routeResponse,
  }) {
    final staff = _toMap(staffResponse);
    final route = _toMap(routeResponse);

    final messages = [
      _findValue(staff, ['message']),
      _findValue(route, ['message']),
    ].whereType<String>().join(' ').toLowerCase();

    if (messages.contains('not assigned to any bus')) {
      return TransportationModel();
    }

    final driver = _findNestedObject(staff, 'driver');
    final helper = _findNestedObject(staff, 'helper');

    final driverName = _firstValue([
      _findValue(driver, ['name', 'full_name', 'staff_name']),
      _findValue(staff, [
        'driver_name',
        'drivername',
      ]),
    ]);

    final helperName = _firstValue([
      _findValue(helper, ['name', 'full_name', 'staff_name']),
      _findValue(staff, [
        'helper_name',
        'helpername',
      ]),
    ]);

    final helperPhone = _firstValue([
      _findValue(helper, [
        'phone',
        'phone_number',
        'mobile',
        'contact',
      ]),
      _findValue(staff, [
        'helper_phone',
        'helper_phone_number',
        'phone_number',
      ]),
    ]);

    final stops = _extractStops(route);

    final assigned = driverName != null ||
        helperName != null ||
        stops.isNotEmpty;

    return TransportationModel(
      driverName: driverName,
      helperName: helperName,
      helperPhone: helperPhone,
      busStops: stops,
      isAssigned: assigned,
    );
  }

  static Map<String, dynamic> _toMap(dynamic value) {
    if (value is Map<String, dynamic>) return value;

    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }

    return {};
  }

  static String? _firstValue(List<dynamic> values) {
    for (final value in values) {
      if (value != null && value.toString().trim().isNotEmpty) {
        return value.toString();
      }
    }
    return null;
  }

  static dynamic _findValue(
    dynamic data,
    List<String> keys,
  ) {
    if (data is Map) {
      for (final entry in data.entries) {
        final key = entry.key.toString().toLowerCase();

        if (keys.contains(key) && entry.value != null) {
          if (entry.value is! Map && entry.value is! List) {
            return entry.value;
          }
        }
      }

      for (final value in data.values) {
        final result = _findValue(value, keys);
        if (result != null) return result;
      }
    }

    if (data is List) {
      for (final item in data) {
        final result = _findValue(item, keys);
        if (result != null) return result;
      }
    }

    return null;
  }

  static Map<String, dynamic> _findNestedObject(
    dynamic data,
    String target,
  ) {
    if (data is Map) {
      for (final entry in data.entries) {
        if (entry.key.toString().toLowerCase() == target &&
            entry.value is Map) {
          return _toMap(entry.value);
        }
      }

      for (final value in data.values) {
        final result = _findNestedObject(value, target);
        if (result.isNotEmpty) return result;
      }
    }

    if (data is List) {
      for (final item in data) {
        final result = _findNestedObject(item, target);
        if (result.isNotEmpty) return result;
      }
    }

    return {};
  }

  static List<BusStopModel> _extractStops(dynamic data) {
    final result = <BusStopModel>[];

    void search(dynamic value) {
      if (value is Map) {
        for (final entry in value.entries) {
          final key = entry.key.toString().toLowerCase();

          if ([
            'stops',
            'bus_stops',
            'route_details',
            'route_stops',
            'stop_details',
          ].contains(key) &&
              entry.value is List) {
            for (final item in entry.value) {
              final stop = BusStopModel.fromJson(_toMap(item));
              if (stop.name != null) result.add(stop);
            }
          }
        }

        for (final item in value.values) {
          search(item);
        }
      } else if (value is List) {
        for (final item in value) {
          search(item);
        }
      }
    }

    search(data);

    // Avoid duplicate stops if the response has nested route objects.
    final unique = <String, BusStopModel>{};

    for (final stop in result) {
      final key = '${stop.name}_${stop.pickupTime}_${stop.dropTime}';
      unique[key] = stop;
    }

    return unique.values.toList();
  }
}

class BusStopModel {
  final String? name;
  final String? pickupTime;
  final String? dropTime;

  BusStopModel({
    this.name,
    this.pickupTime,
    this.dropTime,
  });

  factory BusStopModel.fromJson(Map<String, dynamic> json) {
    String? getValue(List<String> keys) {
      for (final key in keys) {
        final value = json[key];

        if (value != null && value.toString().trim().isNotEmpty) {
          return value.toString();
        }
      }

      return null;
    }

    return BusStopModel(
      name: getValue([
        'bus_stop',
        'stop_name',
        'name',
        'pickup_point',
        'location',
      ]),
      pickupTime: getValue([
        'pickup_time',
        'pickup',
        'pick_up_time',
      ]),
      dropTime: getValue([
        'drop_time',
        'drop',
        'dropoff_time',
        'drop_off_time',
      ]),
    );
  }
}

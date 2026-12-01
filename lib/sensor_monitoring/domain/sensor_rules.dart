import '../../shared/domain/data_record.dart';

bool isOnlineSensor(DataRecord sensor) => sensor.text('connection') == 'online';

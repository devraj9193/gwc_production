import 'raw_materials_model.dart';

class RawMaterialTypesModel {
  int? status;
  int? errorCode;
  String? typeId;
  String? typeName;
  Data? data;

  RawMaterialTypesModel(
      {this.status, this.errorCode, this.typeId, this.typeName, this.data});

  RawMaterialTypesModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    errorCode = json['errorCode'];
    typeId = json['type_id'].toString();
    typeName = json['type_name'].toString();
    if (json['data'] is Map<String, dynamic>) {
      data = Data.fromJson(json['data']);
    } else {
      data = Data(subItems: {}); // <-- empty category map
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    data['errorCode'] = errorCode;
    data['type_id'] = typeId;
    data['type_name'] = typeName;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class Data {
  Map<String, List<SubItems>>? subItems;

  Data(
      {this.subItems});

  Data.fromJson(Map<String, dynamic> json) {
    if(json.isNotEmpty){
      subItems = {};
      json.forEach((key, value) {
        subItems!.putIfAbsent(key, () => List.from(value).map((element) => SubItems.fromJson(element)).toList());
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> map = {};

    if (subItems != null) {
      subItems!.forEach((key, value) {
        map[key] = value.map((e) => e.toJson()).toList();
      });
    }

    return map;
  }
}


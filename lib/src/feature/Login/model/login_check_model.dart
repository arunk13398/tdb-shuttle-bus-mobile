class LoginCheckModel {
  String? email;
  String? password;
  String? devicetype;
  String? devicetoken;
  String? ip;

  LoginCheckModel(
      {this.email, this.password, this.devicetype, this.devicetoken, this.ip});

  LoginCheckModel.fromJson(Map<String, dynamic> json) {
    email = json['email'];
    password = json['password'];
    devicetype = json['devicetype'];
    devicetoken = json['devicetoken'];
    ip = json['ip'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['email'] = this.email;
    data['password'] = this.password;
    data['devicetype'] = this.devicetype;
    data['devicetoken'] = this.devicetoken;
    data['ip'] = this.ip;
    return data;
  }
}
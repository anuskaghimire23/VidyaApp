class BankDetailsModel {
    BankDetailsModel({
        required this.data,
    });

    final List<Datum> data;

    factory BankDetailsModel.fromJson(Map<String, dynamic> json){ 
        return BankDetailsModel(
            data: json["data"] == null ? [] : List<Datum>.from(json["data"]!.map((x) => Datum.fromJson(x))),
        );
    }

}

class Datum {
    Datum({
        required this.id,
        required this.bankName,
        required this.accountName,
        required this.accountNumber,
        required this.branch,
        required this.instructions,
        required this.qrUrl,
    });

    final int? id;
    final String? bankName;
    final String? accountName;
    final String? accountNumber;
    final String? branch;
    final String? instructions;
    final String? qrUrl;

    factory Datum.fromJson(Map<String, dynamic> json){ 
        return Datum(
            id: json["id"],
            bankName: json["bank_name"],
            accountName: json["account_name"],
            accountNumber: json["account_number"],
            branch: json["branch"],
            instructions: json["instructions"],
            qrUrl: json["qr_url"],
        );
    }

}

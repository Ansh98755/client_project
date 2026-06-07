import 'package:owner/app/util/json_parser.dart';

class ProductsListModel {
  int? id;
  int? freelacerId;
  String? cover;
  String? name;
  String? images;
  double? originalPrice;
  double? sellPrice;
  double? discount;
  int? cateId;
  int? subCateId;
  int? inHome;
  int? isSingle;
  int? haveGram;
  String? gram;
  int? haveKg;
  String? kg;
  int? havePcs;
  String? pcs;
  int? haveLiter;
  String? liter;
  int? haveMl;
  String? ml;
  String? descriptions;
  String? keyFeatures;
  String? disclaimer;
  String? expDate;
  int? inOffer;
  int? inStock;
  double? rating;
  int? totalRating;
  int? status;
  String? extraField;
  late int quantity;

  ProductsListModel({
    this.id,
    this.freelacerId,
    this.cover,
    this.name,
    this.images,
    this.originalPrice,
    this.sellPrice,
    this.discount,
    this.cateId,
    this.subCateId,
    this.inHome,
    this.isSingle,
    this.haveGram,
    this.gram,
    this.haveKg,
    this.kg,
    this.havePcs,
    this.pcs,
    this.haveLiter,
    this.liter,
    this.haveMl,
    this.ml,
    this.descriptions,
    this.keyFeatures,
    this.disclaimer,
    this.expDate,
    this.inOffer,
    this.inStock,
    this.rating,
    this.totalRating,
    this.status,
    this.extraField,
    this.quantity = 0,
  });

  ProductsListModel.fromJson(Map<String, dynamic> json) {
    id = json.parseInt('id');
    freelacerId = json.parseInt('freelacer_id');
    cover = json['cover'];
    name = json['name'];
    images = json['images'];
    originalPrice = json.parseDouble('original_price');
    sellPrice = json.parseDouble('sell_price');
    discount = json.parseDouble('discount');
    cateId = json.parseInt('cate_id');
    subCateId = json.parseInt('sub_cate_id');
    inHome = json.parseInt('in_home');
    isSingle = json.parseInt('is_single');
    haveGram = json.parseInt('have_gram');
    gram = json['gram'];
    haveKg = json.parseInt('have_kg');
    kg = json['kg'];
    havePcs = json.parseInt('have_pcs');
    pcs = json['pcs'];
    haveLiter = json.parseInt('have_liter');
    liter = json['liter'];
    haveMl = json.parseInt('have_ml');
    ml = json['ml'];
    descriptions = json['descriptions'];
    keyFeatures = json['key_features'];
    disclaimer = json['disclaimer'];
    expDate = json['exp_date'];
    inOffer = json.parseInt('in_offer');
    inStock = json.parseInt('in_stock');
    rating = json.parseDouble('rating');
    totalRating = json.parseInt('total_rating');
    status = json.parseInt('status');
    extraField = json['extra_field'];
    quantity = json.parseInt('quantity') ?? 0;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['freelacer_id'] = freelacerId;
    data['cover'] = cover;
    data['name'] = name;
    data['images'] = images;
    data['original_price'] = originalPrice;
    data['sell_price'] = sellPrice;
    data['discount'] = discount;
    data['cate_id'] = cateId;
    data['sub_cate_id'] = subCateId;
    data['in_home'] = inHome;
    data['is_single'] = isSingle;
    data['have_gram'] = haveGram;
    data['gram'] = gram;
    data['have_kg'] = haveKg;
    data['kg'] = kg;
    data['have_pcs'] = havePcs;
    data['pcs'] = pcs;
    data['have_liter'] = haveLiter;
    data['liter'] = liter;
    data['have_ml'] = haveMl;
    data['ml'] = ml;
    data['descriptions'] = descriptions;
    data['key_features'] = keyFeatures;
    data['disclaimer'] = disclaimer;
    data['exp_date'] = expDate;
    data['in_offer'] = inOffer;
    data['in_stock'] = inStock;
    data['rating'] = rating;
    data['total_rating'] = totalRating;
    data['status'] = status;
    data['extra_field'] = extraField;
    data['quantity'] = quantity;
    return data;
  }
}

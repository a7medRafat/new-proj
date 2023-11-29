class BranchMealCategoryModel {
  int? id;
  String? name;
  int? branchId;

  BranchMealCategoryModel({
    this.id,
    this.name,
    this.branchId,
  });

  BranchMealCategoryModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    branchId = json['branch_id'];
  }
}

class NtdataStudent {
  final String docid;
  final String uid;
  final String name;
  final String token;
  final String department;
  bool isSelected;

  NtdataStudent(this.docid, this.uid,this.name,this.token,this.department, {this.isSelected = false} );
}

abstract class WalletProviderBase {
  Future<dynamic> getWalletDetails({int? limit});
  Future<dynamic> getWalletBalance();
}

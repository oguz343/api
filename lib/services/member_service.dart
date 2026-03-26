import '../core/constants/api_constants.dart';
import '../core/network/api_client.dart';
import '../models/member_model.dart';

class MemberService {
  final ApiClient _apiClient = ApiClient();

  Future<List<MemberModel>> getActiveMembers({String? searchTerm}) async {
    String url = '${ApiConstants.members}/active';

    if (searchTerm != null && searchTerm.trim().isNotEmpty) {
      url += '?searchTerm=${Uri.encodeComponent(searchTerm.trim())}';
    }

    final data = await _apiClient.get(url) as List;
    return data.map((e) => MemberModel.fromJson(e)).toList();
  }

  Future<List<MemberModel>> getPassiveMembers() async {
    final data = await _apiClient.get('${ApiConstants.members}/passive') as List;
    return data.map((e) => MemberModel.fromJson(e)).toList();
  }

  Future<MemberModel> getMemberById(int id) async {
    final data = await _apiClient.get('${ApiConstants.members}/$id');
    return MemberModel.fromJson(data);
  }

  Future<void> createMember(MemberModel member) async {
    await _apiClient.post(
      ApiConstants.members,
      body: member.toCreateJson(),
    );
  }

  Future<void> updateMember(MemberModel member) async {
    await _apiClient.put(
      '${ApiConstants.members}/${member.id}',
      body: member.toUpdateJson(),
    );
  }

  Future<void> passiveMember(int id) async {
    await _apiClient.delete('${ApiConstants.members}/$id');
  }

  Future<void> activateMember(int id) async {
    await _apiClient.post('${ApiConstants.members}/$id/activate');
  }
}
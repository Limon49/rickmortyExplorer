import 'package:dio/dio.dart';
import '../../domain/models/character_response_model.dart';

abstract class RemoteDataSource {
  Future<CharacterResponseModel> getCharacters({
    int page = 1,
    String? name,
    String? status,
  });
  
  Future<CharacterResult> getCharacterById(String id);
}

class RemoteDataSourceImpl implements RemoteDataSource {
  final Dio dio;

  RemoteDataSourceImpl(this.dio);

  @override
  Future<CharacterResponseModel> getCharacters({
    int page = 1,
    String? name,
    String? status,
  }) async {
    final queryParams = <String, dynamic>{
      'page': page,
    };
    
    if (name != null && name.isNotEmpty) {
      queryParams['name'] = name;
    }
    
    if (status != null && status.isNotEmpty) {
      queryParams['status'] = status;
    }

    final response = await dio.get(
      '/character',
      queryParameters: queryParams,
    );

    return CharacterResponseModel.fromJson(response.data);
  }

  @override
  Future<CharacterResult> getCharacterById(String id) async {
    final response = await dio.get('/character/$id');
    return CharacterResult.fromJson(response.data);
  }
}

import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'file_scelto.dart';

part 'sceglitore_file.g.dart';

enum FonteAllegato { fotocamera, galleria, pdf }

abstract interface class SceglitoreFile {
  Future<FileScelto?> scegli(FonteAllegato fonte);
}

class SceglitoreFileReale implements SceglitoreFile {
  SceglitoreFileReale({ImagePicker? immagini})
    : _immagini = immagini ?? ImagePicker();

  final ImagePicker _immagini;

  @override
  Future<FileScelto?> scegli(FonteAllegato fonte) async {
    if (fonte == FonteAllegato.pdf) {
      final file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
      );
      if (file == null) return null;
      final bytes = await file.readAsBytes();
      return FileScelto.daFile(byte: bytes, nome: file.name);
    }
    final xfile = await _immagini.pickImage(
      source: fonte == FonteAllegato.fotocamera
          ? ImageSource.camera
          : ImageSource.gallery,
      maxWidth: 1600,
      maxHeight: 1600,
      imageQuality: 80,
    );
    if (xfile == null) return null;
    return FileScelto.daFile(byte: await xfile.readAsBytes(), nome: xfile.name);
  }
}

/// Fotocamera, galleria e PDF; nei test un finto.
@Riverpod(keepAlive: true)
SceglitoreFile sceglitoreFile(Ref ref) => SceglitoreFileReale();

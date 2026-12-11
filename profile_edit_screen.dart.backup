import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:file_selector/file_selector.dart';
import 'package:flutter/material.dart';

import '../store.dart';
import '../theme.dart';

/// 프로필 화면과 설정에 함께 쓰는 원형 사진입니다.
class MiRoomProfileAvatar extends StatelessWidget {
  const MiRoomProfileAvatar({
    super.key,
    required this.photoBase64,
    this.radius = 24,
  });

  final String photoBase64;
  final double radius;

  @override
  Widget build(BuildContext context) {
    Uint8List? photo;
    if (photoBase64.isNotEmpty) {
      try {
        photo = base64Decode(photoBase64);
      } catch (_) {
        photo = null;
      }
    }

    final placeholder = Icon(
      Icons.person_rounded,
      size: radius * 1.05,
      color: MiColors.lavender,
    );
    return CircleAvatar(
      radius: radius,
      backgroundColor: const Color(0xFFF0E4FB),
      child: ClipOval(
        child: photo == null
            ? placeholder
            : Image.memory(
                photo,
                width: radius * 2,
                height: radius * 2,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => placeholder,
              ),
      ),
    );
  }
}

class ProfileEditScreen extends StatefulWidget {
  const ProfileEditScreen({super.key, required this.store});

  final MiRoomStore store;

  @override
  State<ProfileEditScreen> createState() => _ProfileEditScreenState();
}

class _ProfileEditScreenState extends State<ProfileEditScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _nicknameController;
  Uint8List? _previewPhoto;
  String? _newPhotoBase64;
  bool _isSaving = false;
  bool _isPicking = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.store.profileName);
    _nicknameController = TextEditingController(text: widget.store.nickname);
    final existing = widget.store.profilePhotoBase64;
    if (existing.isNotEmpty) {
      try {
        _previewPhoto = base64Decode(existing);
      } catch (_) {
        _previewPhoto = null;
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _nicknameController.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    if (_isPicking) return;
    setState(() => _isPicking = true);
    try {
      const imageTypes = XTypeGroup(
        label: '사진',
        extensions: <String>['png', 'jpg', 'jpeg', 'webp'],
      );
      final selected = await openFile(
        acceptedTypeGroups: <XTypeGroup>[imageTypes],
      );
      if (selected == null) return;
      // 큰 원본을 그대로 SharedPreferences에 넣지 않고 크기를 줄여 저장합니다.
      if ((await selected.length()) > 12 * 1024 * 1024) {
        _showMessage('12MB 이하 사진을 선택해 주세요.');
        return;
      }
      final input = await selected.readAsBytes();
      final codec = await ui.instantiateImageCodec(
        input,
        targetWidth: 320,
        targetHeight: 320,
        allowUpscaling: false,
      );
      final frame = await codec.getNextFrame();
      final image = frame.image;
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      image.dispose();
      codec.dispose();
      if (data == null) {
        _showMessage('사진을 변환하지 못했어요. 다른 사진을 선택해 주세요.');
        return;
      }
      final resized = data.buffer.asUint8List(
        data.offsetInBytes,
        data.lengthInBytes,
      );
      if (!mounted) return;
      setState(() {
        _previewPhoto = resized;
        _newPhotoBase64 = base64Encode(resized);
      });
    } catch (error) {
      _showMessage('사진을 불러오지 못했어요. PNG 또는 JPG 사진으로 다시 시도해 주세요.');
    } finally {
      if (mounted) setState(() => _isPicking = false);
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> _save() async {
    if (_isSaving || !(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _isSaving = true);
    try {
      await widget.store.updateProfile(
        name: _nameController.text.trim(),
        newNickname: _nicknameController.text.trim(),
        photoBase64: _newPhotoBase64,
      );
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (_) {
      _showMessage('프로필을 저장하지 못했어요. 다시 시도해 주세요.');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const plum = Color(0xFF4D263C);
    const lavender = Color(0xFF9D73DD);
    return Scaffold(
      backgroundColor: const Color(0xFFFAF7FF),
      appBar: AppBar(
        title: const Text('내 프로필'),
        centerTitle: true,
        backgroundColor: const Color(0xFFFAF7FF),
        elevation: 0,
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 20),
            children: [
              Container(
                padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 65,
                      backgroundColor: const Color(0xFFF0E4FB),
                      child: ClipOval(
                        child: _previewPhoto == null
                            ? const Icon(Icons.person_rounded,
                                size: 67, color: lavender)
                            : Image.memory(
                                _previewPhoto!,
                                width: 130,
                                height: 130,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) =>
                                    const Icon(Icons.person_rounded,
                                        size: 67, color: lavender),
                              ),
                      ),
                    ),
                    const SizedBox(height: 15),
                    TextButton.icon(
                      onPressed: _isPicking || _isSaving ? null : _pickPhoto,
                      icon: const Icon(Icons.camera_alt_outlined),
                      label: Text(_isPicking ? '사진 선택 중...' : '프로필 사진 변경'),
                    ),
                    if (_previewPhoto != null)
                      TextButton(
                        onPressed: _isSaving
                            ? null
                            : () => setState(() {
                                  _previewPhoto = null;
                                  _newPhotoBase64 = '';
                                }),
                        child: const Text('기본 이미지로 변경'),
                      ),
                    const SizedBox(height: 4),
                    const Text('PNG · JPG · WEBP / 최대 12MB',
                        style: TextStyle(color: Color(0xFF8B8095), fontSize: 12)),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              const Text('기본 정보',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: plum)),
              const SizedBox(height: 13),
              Container(
                padding: const EdgeInsets.all(19),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(23),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text('이름', style: TextStyle(fontWeight: FontWeight.w700, color: plum)),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _nameController,
                      maxLength: 20,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        hintText: '이름을 입력해 주세요',
                        counterText: '',
                      ),
                    ),
                    const SizedBox(height: 21),
                    const Text('닉네임', style: TextStyle(fontWeight: FontWeight.w700, color: plum)),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _nicknameController,
                      maxLength: 12,
                      textInputAction: TextInputAction.done,
                      decoration: const InputDecoration(
                        hintText: '판사님의 닉네임',
                        counterText: '',
                      ),
                      validator: (value) {
                        final nickname = (value ?? '').trim();
                        if (nickname.isEmpty) return '닉네임을 입력해 주세요.';
                        if (nickname.length < 2) return '닉네임은 2글자 이상 입력해 주세요.';
                        return null;
                      },
                    ),
                    const SizedBox(height: 21),
                    const Text('이메일', style: TextStyle(fontWeight: FontWeight.w700, color: plum)),
                    const SizedBox(height: 8),
                    TextFormField(
                      initialValue: widget.store.email,
                      enabled: false,
                      decoration: const InputDecoration(
                        helperText: '이메일 변경은 지원하지 않아요.',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              SizedBox(
                height: 54,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: lavender,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: _isSaving ? null : _save,
                  child: Text(_isSaving ? '저장 중...' : '변경사항 저장하기',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                ),
              ),
              const SizedBox(height: 14),
              const Text('이 프로필은 현재 기기에 저장됩니다.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: Color(0xFF8B8095))),
            ],
          ),
        ),
      ),
    );
  }
}

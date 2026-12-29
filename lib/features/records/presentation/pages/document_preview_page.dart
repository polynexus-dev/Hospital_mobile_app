import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

class DocumentPreviewPage extends StatefulWidget {
  final String title;
  final String category;
  final String date;
  final String fileUrl;
  final Dio dio;

  const DocumentPreviewPage({
    super.key,
    required this.title,
    required this.category,
    required this.date,
    required this.fileUrl,
    required this.dio,
  });

  @override
  State<DocumentPreviewPage> createState() =>
      _DocumentPreviewPageState();
}

class _DocumentPreviewPageState
    extends State<DocumentPreviewPage> {
  Uint8List? _imageBytes;

  bool _isLoading = false;

  String? _errorMessage;

  int? _statusCode;

  String? _contentType;

  bool get _isImage {
    final lower = widget.fileUrl.toLowerCase();

    return lower.endsWith('.png') ||
        lower.endsWith('.jpg') ||
        lower.endsWith('.jpeg') ||
        lower.contains('.png?') ||
        lower.contains('.jpg?') ||
        lower.contains('.jpeg?');
  }

  @override
  void initState() {
    super.initState();

    if (_isImage) {
      _loadImage();
    }
  }

  Future<void> _loadImage() async {
    if (widget.fileUrl.isEmpty) {
      if (!mounted) {
        return;
      }

      setState(() {
        _errorMessage = 'Preview is not available.';
      });

      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _imageBytes = null;
      _statusCode = null;
      _contentType = null;
    });

    try {
      debugPrint(
        'DOCUMENT PREVIEW URL: ${widget.fileUrl}',
      );

      final response = await widget.dio.get<List<int>>(
        widget.fileUrl,
        options: Options(
          responseType: ResponseType.bytes,
          validateStatus: (_) => true,
        ),
      );

      if (!mounted) {
        return;
      }

      final statusCode = response.statusCode;

      final contentType =
      response.headers.value('content-type');

      debugPrint(
        'DOCUMENT PREVIEW STATUS: $statusCode',
      );

      debugPrint(
        'DOCUMENT PREVIEW CONTENT TYPE: $contentType',
      );

      debugPrint(
        'DOCUMENT PREVIEW RESPONSE SIZE: '
            '${response.data?.length ?? 0}',
      );

      if (statusCode != 200) {
        setState(() {
          _isLoading = false;
          _statusCode = statusCode;
          _contentType = contentType;
          _errorMessage =
          'The document could not be loaded.\n\n'
              'HTTP Status: $statusCode\n'
              'Content-Type: ${contentType ?? 'unknown'}\n\n'
              'URL:\n${widget.fileUrl}';
        });

        return;
      }

      final bytes = response.data;

      if (bytes == null || bytes.isEmpty) {
        setState(() {
          _isLoading = false;
          _statusCode = statusCode;
          _contentType = contentType;
          _errorMessage =
          'The server returned an empty file.\n\n'
              'URL:\n${widget.fileUrl}';
        });

        return;
      }

      if (contentType != null &&
          !contentType.toLowerCase().startsWith('image/')) {
        setState(() {
          _isLoading = false;
          _statusCode = statusCode;
          _contentType = contentType;
          _errorMessage =
          'The server did not return an image.\n\n'
              'Content-Type: $contentType\n\n'
              'URL:\n${widget.fileUrl}';
        });

        return;
      }

      setState(() {
        _imageBytes = Uint8List.fromList(bytes);
        _isLoading = false;
        _statusCode = statusCode;
        _contentType = contentType;
      });
    } on DioException catch (e) {
      if (!mounted) {
        return;
      }

      debugPrint(
        'DOCUMENT PREVIEW DIO ERROR: ${e.message}',
      );

      debugPrint(
        'DOCUMENT PREVIEW STATUS: '
            '${e.response?.statusCode}',
      );

      debugPrint(
        'DOCUMENT PREVIEW URL: ${widget.fileUrl}',
      );

      setState(() {
        _isLoading = false;
        _statusCode = e.response?.statusCode;
        _contentType =
            e.response?.headers.value('content-type');

        _errorMessage =
        'Unable to load the document.\n\n'
            'Error: ${e.message ?? 'Unknown error'}\n'
            'HTTP Status: '
            '${e.response?.statusCode ?? 'No response'}\n\n'
            'URL:\n${widget.fileUrl}';
      });
    } catch (e) {
      if (!mounted) {
        return;
      }

      debugPrint(
        'DOCUMENT PREVIEW ERROR: $e',
      );

      setState(() {
        _isLoading = false;
        _errorMessage =
        'Unable to load the document.\n\n'
            'Error: $e\n\n'
            'URL:\n${widget.fileUrl}';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Report Preview',
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                Text(
                  widget.title.isEmpty
                      ? 'Uploaded Report'
                      : widget.title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  widget.category.isEmpty
                      ? 'Other'
                      : widget.category,
                ),
                const SizedBox(height: 4),
                Text(
                  widget.date,
                  style: const TextStyle(
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),
          const Divider(),
          Expanded(
            child: _buildPreview(),
          ),
        ],
      ),
    );
  }

  Widget _buildPreview() {
    if (widget.fileUrl.isEmpty) {
      return const Center(
        child: Text(
          'Preview is not available.',
        ),
      );
    }

    if (_isImage) {
      if (_isLoading) {
        return const Center(
          child: CircularProgressIndicator(),
        );
      }

      if (_imageBytes != null) {
        return InteractiveViewer(
          child: Center(
            child: Image.memory(
              _imageBytes!,
              fit: BoxFit.contain,
              errorBuilder: (
                  context,
                  error,
                  stackTrace,
                  ) {
                return Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    'The server returned data, '
                        'but Flutter could not decode it as an image.\n\n'
                        'Content-Type: '
                        '${_contentType ?? 'unknown'}',
                    textAlign: TextAlign.center,
                  ),
                );
              },
            ),
          ),
        );
      }

      if (_errorMessage != null) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment:
            MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline,
                size: 56,
              ),
              const SizedBox(height: 16),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _loadImage,
                child: const Text(
                  'Retry',
                ),
              ),
            ],
          ),
        );
      }

      return const Center(
        child: Text(
          'Unable to preview this image.',
        ),
      );
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment:
          MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.picture_as_pdf_outlined,
              size: 72,
            ),
            const SizedBox(height: 16),
            const Text(
              'PDF Report',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'The report was uploaded successfully. '
                  'PDF rendering can be connected to the '
                  'project PDF viewer used by the app.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
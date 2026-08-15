enum PageSize { a4, letter, a5, original }

enum PageOrientation { portrait, landscape, auto }

enum PageMargin { none, small, medium, large }

enum ImageFit { fit, fill }

enum PageBackground { white, black }

enum PdfQuality { high, balanced, smallFile }

class PdfSettings {
  final PageSize pageSize;
  final PageOrientation orientation;
  final PageMargin margin;
  final ImageFit imageFit;
  final PageBackground background;
  final PdfQuality quality;
  final bool showPageNumbers;

  const PdfSettings({
    this.pageSize = PageSize.a4,
    this.orientation = PageOrientation.auto,
    this.margin = PageMargin.none,
    this.imageFit = ImageFit.fit,
    this.background = PageBackground.white,
    this.quality = PdfQuality.balanced,
    this.showPageNumbers = false,
  });

  PdfSettings copyWith({
    PageSize? pageSize,
    PageOrientation? orientation,
    PageMargin? margin,
    ImageFit? imageFit,
    PageBackground? background,
    PdfQuality? quality,
    bool? showPageNumbers,
  }) {
    return PdfSettings(
      pageSize: pageSize ?? this.pageSize,
      orientation: orientation ?? this.orientation,
      margin: margin ?? this.margin,
      imageFit: imageFit ?? this.imageFit,
      background: background ?? this.background,
      quality: quality ?? this.quality,
      showPageNumbers: showPageNumbers ?? this.showPageNumbers,
    );
  }

  // Helper getters for display strings
  String get pageSizeName {
    switch (pageSize) {
      case PageSize.a4:
        return 'A4';
      case PageSize.letter:
        return 'Letter';
      case PageSize.a5:
        return 'A5';
      case PageSize.original:
        return 'Original Image Size';
    }
  }

  String get orientationName {
    switch (orientation) {
      case PageOrientation.portrait:
        return 'Portrait';
      case PageOrientation.landscape:
        return 'Landscape';
      case PageOrientation.auto:
        return 'Auto';
    }
  }

  String get marginName {
    switch (margin) {
      case PageMargin.none:
        return 'None';
      case PageMargin.small:
        return 'Small';
      case PageMargin.medium:
        return 'Medium';
      case PageMargin.large:
        return 'Large';
    }
  }

  String get fitName {
    switch (imageFit) {
      case ImageFit.fit:
        return 'Fit';
      case ImageFit.fill:
        return 'Fill';
    }
  }

  String get backgroundName {
    switch (background) {
      case PageBackground.white:
        return 'White';
      case PageBackground.black:
        return 'Black';
    }
  }

  String get qualityName {
    switch (quality) {
      case PdfQuality.high:
        return 'High';
      case PdfQuality.balanced:
        return 'Balanced';
      case PdfQuality.smallFile:
        return 'Small File';
    }
  }
}

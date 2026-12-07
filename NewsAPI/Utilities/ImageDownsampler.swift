//
//  ImageDownsampler.swift
//  NewsAPI
//
//  Created by Lisa Fellows on 2026-12-05.
//

import UIKit

enum ImageDownsampler {
    static func resize(
        data: Data,
        statusCode: Int,
        width: CGFloat?,
        height: CGFloat?,
        scale: CGFloat
    ) throws -> UIImage? {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil) else {
            return nil
        }

        var options: [CFString: Any] = [
            kCGImageSourceCreateThumbnailFromImageAlways: true,
            kCGImageSourceCreateThumbnailWithTransform: true,
            kCGImageSourceShouldCacheImmediately: true,
        ]

        let maxPixelSize = maxPixelSize(
            source: source,
            width: width,
            height: height,
            scale: scale
        )

        if let maxPixelSize, maxPixelSize > 0  {
            options[kCGImageSourceThumbnailMaxPixelSize] = maxPixelSize
        }

        return try decode(
            from: source,
            options: options as CFDictionary,
            scale: scale,
            statusCode: statusCode
        )
    }

    static func maxPixelSize(
        source: CGImageSource,
        width: CGFloat?,
        height: CGFloat?,
        scale: CGFloat
    ) -> Int? {
        guard (width != nil || height != nil),
              let pixelSize = getPixelSize(from: source)
        else { return nil }

        let longerEdge = max(pixelSize.width, pixelSize.height)
        
        switch (width, height) {
        case let (w?, h?):
           return Int(max(w, h) * scale)

        case let (w?, nil):
            // Longer edge after scaling so width == w * scale
            return Int(longerEdge * (w * scale) / pixelSize.width)

        case let (nil, h?):
            // Longer edge after scaling so height == h * scale
            return Int(longerEdge * (h * scale) / pixelSize.height)

        case (nil, nil):
            return nil
        }
    }

    private static func getPixelSize(from source: CGImageSource) -> CGSize? {
        let sourceProps = CGImageSourceCopyPropertiesAtIndex(source, 0, nil)
        guard let props = sourceProps as? [CFString: Any],
              let width = getDimension(from: props, isWidth: true),
              let height = getDimension(from: props, isWidth: false)
        else { return nil }
        return CGSize(width: width, height: height)
    }

    private static func getDimension(from props: [CFString: Any], isWidth: Bool) -> CGFloat? {
        let key: CFString = isWidth ?
        kCGImagePropertyPixelWidth :
        kCGImagePropertyPixelHeight

        guard let dimension = (props[key] as? NSNumber).map(CGFloat.init(truncating:)),
              dimension > 0
        else { return nil }

        return dimension
    }

    private static func decode(
        from source: CGImageSource,
        index: Int = 0,
        options: CFDictionary,
        scale: CGFloat,
        statusCode: Int
    ) throws -> UIImage {
        let cgImage = CGImageSourceCreateThumbnailAtIndex(source, 0, options)
        guard let cgImage else {
            throw NetworkError.decodingError(
                statusCode: statusCode,
                message: "Failed construct CGImage from source."
            )
        }
        return UIImage(cgImage: cgImage, scale: scale, orientation: .up)
    }
}

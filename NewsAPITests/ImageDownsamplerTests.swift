//
//  ImageDownsamplerTests.swift
//  NewsAPITests
//
//  Created by Lisa Fellows on 2026-12-06.
//

import XCTest
@testable import NewsAPI

final class ImageDownsamplerTests: XCTestCase {
    func testLoadWithNilDimensionsReturnsOriginalSize() throws {
        let size = CGSize(width: 200, height: 200)
        let data = try makeImageData(width: size.width, height: size.height)

        let image = try resize(data: data)
        XCTAssertEqual(image?.size, size)
    }

    func testLoadWithWidthReturnsScaledImage() throws {
        let size = CGSize(width: 500, height: 250)
        let data = try makeImageData(width: size.width, height: size.height)

        let desiredSize = CGSize(width: 250, height: 125)
        let image = try resize(data: data, width: desiredSize.width)

        XCTAssertEqual(image?.size, desiredSize)
    }

    func testLoadWithHeightReturnsScaledImage() throws {
        let size = CGSize(width: 500, height: 250)
        let data = try makeImageData(width: size.width, height: size.height)

        let desiredSize = CGSize(width: 250, height: 125)
        let image = try resize(data: data, height: desiredSize.height)

        XCTAssertEqual(image?.size, desiredSize)
    }

    func testLoadWithExplicitDimensionsReturnsScaledImageFromLargestDimension() throws {
        let size = CGSize(width: 500, height: 250)
        let data = try makeImageData(width: size.width, height: size.height)

        let desiredSize = CGSize(width: 180, height: 90)
        let image = try resize(
            data: data,
            width: desiredSize.width,
            height: desiredSize.height
        )

        XCTAssertEqual(image?.size, desiredSize)
    }

    func testResizeWithBadDataThrowsError() throws {
        do {
            let data = Data("not an image".utf8)
            _ = try resize(data: data)
            XCTFail("Expected to throw")
        } catch {
            let expected = NetworkError.decodingError(
                statusCode: 200,
                message: "Failed construct CGImage from source."
            )
            XCTAssertEqual(error as? NetworkError, expected)
        }
    }

    private func makeImageData(width: CGFloat, height: CGFloat) throws -> Data {
        let image = TestSupport.makeImage(width: width, height: height)
        let data = TestSupport.makeImageData(from: image)
        return try XCTUnwrap(data)
    }

    private func resize(
        data: Data,
        width: CGFloat? = nil,
        height: CGFloat? = nil
    ) throws -> UIImage? {
        try ImageDownsampler.resize(
            data: data,
            statusCode: 200,
            width: width,
            height: height,
            scale: 1
        )
    }
}

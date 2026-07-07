//
//  MovieRepositoryMock.swift
//  MovieDB
//
//  Created by Mohammad Azri Khairuddin on 03/07/26.
//

import Foundation
@testable import MovieDBDataLayer

public final class MovieRepositoryMock: MovieRepository, @unchecked Sendable {
    var movieEntity: Result<MoviePageEntity, Error> = .failure(NetworkError.invalidResponse)
    var genreEntity: Result<[GenreEntity], Error> = .failure(NetworkError.invalidResponse)
    var movieDetailEntity: Result<MovieDetailEntity, Error> = .failure(NetworkError.invalidResponse)
    var reviewsEntity: Result<ReviewPageEntity, Error> = .failure(NetworkError.invalidResponse)
    
    public func getMovies(page: Int, genreId: Int?) async throws -> MoviePageEntity {
        try movieEntity.get()
    }
    
    public func getGenres() async throws -> [GenreEntity] {
        try genreEntity.get()
    }
    
    public func getMovieDetail(movieId: Int) async throws -> MovieDetailEntity {
        try movieDetailEntity.get()
    }
    
    public func getReviews(movieId: Int, page: Int) async throws -> ReviewPageEntity {
        try reviewsEntity.get()
    }
}

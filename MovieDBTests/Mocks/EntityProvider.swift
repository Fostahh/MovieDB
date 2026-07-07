//
//  EntityProvider.swift
//  MovieDBTests
//
//  Created by Mohammad Azri Khairuddin on 07/07/26.
//

import MovieDBDataLayer

enum EntityProvider {
    static func makePage(totalPages: Int) -> MoviePageEntity {
        MoviePageEntity(movies: [makeMovie()], page: 1, totalPages: totalPages)
    }

    static func makeMovie(id: Int? = 1) -> MovieEntity {
        MovieEntity(
            adult: false,
            backdropPath: "Backdrop Path",
            genreIDS: nil,
            id: id,
            title: "Title",
            originalLanguage: nil,
            originalTitle: nil,
            overview: "Overview",
            popularity: nil,
            posterPath: "/poster.jpg",
            releaseDate: nil,
            softcore: nil,
            video: nil,
            voteAverage: nil,
            voteCount: nil
        )
    }
}

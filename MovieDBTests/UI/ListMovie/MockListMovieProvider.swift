//
//  MockListMovieProvider.swift
//  MovieDB
//
//  Created by Mohammad Azri Khairuddin on 03/07/26.
//

import Testing
import Foundation
@testable import MovieDB
@testable import MovieDBDataLayer

@MainActor
class MockListMovieView: ListMoviePresenterToView {
    var presenter: ListMovieViewToPresenter?
    
    var genreState: GenreUIState?
    func renderGenreState(_ state: GenreUIState) {
        genreState = state
    }
    
    var movieState: MovieUIState?
    func renderMovieState(_ state: MovieUIState) {
        movieState = state
    }
    
    var isNoMoreMovies = false
    func showNoMoreMovies() {
        isNoMoreMovies = true
    }
    
    var errorMessage: String?
    func showError(_ message: String) {
        errorMessage = message
    }
    
    var isLoadingFooter: Bool = false
    func showLoadingFooter() { isLoadingFooter = true }
    func hideLoadingFooter() { isLoadingFooter = false }
    
    func reset() {
        genreState = nil
        movieState = nil
        isNoMoreMovies = false
        errorMessage = nil
        isLoadingFooter = false
    }
}

@MainActor
class MockListMovieRouter: ListMoviePresenterToRouter {
    var presenter: ListMovieRouterToPresenter?
    var navigator: Navigator?
    
    var isNavigatingToDetail: Bool = false
    var movieId: Int?
    func showDetail(_ view: ListMoviePresenterToView?, movieId: Int) {
        isNavigatingToDetail = true
        self.movieId = movieId
    }
}

// MARK: - Helper Methods

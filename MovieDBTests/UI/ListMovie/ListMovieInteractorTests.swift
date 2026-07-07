//
//  ListMovieInteractorTests.swift
//  MovieDB
//
//  Created by Mohammad Azri Khairuddin on 03/07/26.
//

import Foundation
import Testing
@testable import MovieDB
@testable import MovieDBDataLayer

@MainActor
struct ListMovieInteractorTests {
    private let movieRepositoryMock: MovieRepositoryMock
    private let interactor: ListMoviePresenterToInteractor
    private let view: MockListMovieView
    private let router: MockListMovieRouter
    private let presenter: ListMoviePresenter
    
    init() {
        movieRepositoryMock = MovieRepositoryMock()
        interactor = ListMovieInteractor(repository: movieRepositoryMock)
        view = MockListMovieView()
        router = MockListMovieRouter()
        presenter = ListMoviePresenter(imageURLBuilder: ImageURLBuilder(baseURL: "https://image.example.com"))
        
        presenter.view = view
        presenter.interactor = interactor
        presenter.router = router
        view.presenter = presenter
        interactor.presenter = presenter
        router.presenter = presenter
    }
    
    // MARK: - Errors
    @Test func fetchGenres_error_deliversNetworkErrorMessage() async {
        movieRepositoryMock.genreEntity = .failure(NetworkError.invalidURL)
        
        interactor.fetchGenres()
        await waitUntil(view.genreState != nil)
        
        #expect(view.genreState == .error(message: NetworkError.invalidURL.errorMessage))
    }
    
    @Test func fetchMovies_error_deliversNetworkErrorMessage() async {
        movieRepositoryMock.movieEntity = .failure(NetworkError.invalidResponse)
        
        interactor.fetchMovies(genreId: nil)
        await waitUntil(view.movieState != nil && view.movieState != .loading)
        
        #expect(view.movieState == .error(message: NetworkError.invalidResponse.errorMessage))
    }
    
    // MARK: - Pagination
    @Test func fetchMoreMovies_withMorePages_appendsNextPage() async {
        movieRepositoryMock.movieEntity = .success(EntityProvider.makePage(totalPages: 5))
        interactor.fetchMovies(genreId: nil)
        await waitUntil(view.movieState == .success)
        
        interactor.fetchMoreMovies()
        await waitUntil(presenter.numberOfMovies == 2)
        
        #expect(presenter.numberOfMovies == 2)
        #expect(view.movieState == .success)
    }
    
    @Test func fetchMoreMovies_pastLastPage_reportsEndOfMovies() async {
        movieRepositoryMock.movieEntity = .success(EntityProvider.makePage(totalPages: 1))
        interactor.fetchMovies(genreId: nil)
        await waitUntil(view.movieState == .success)
        
        interactor.fetchMoreMovies()
        
        #expect(view.isNoMoreMovies)
        #expect(view.isLoadingFooter == false)
        #expect(presenter.numberOfMovies == 1)
    }
    
    @Test func fetchMoreMovies_whileAlreadyFetching_isIgnored() async {
        movieRepositoryMock.movieEntity = .success(EntityProvider.makePage(totalPages: 5))
        interactor.fetchMovies(genreId: nil)
        await waitUntil(view.movieState == .success)
        
        interactor.fetchMoreMovies()
        interactor.fetchMoreMovies()
        await waitUntil(presenter.numberOfMovies == 2)
        
        #expect(presenter.numberOfMovies == 2)
    }
    
    // MARK: - Stale responses (genre switched mid-fetch)
    @Test func fetchMovies_newGenreWhileFetching_dropsStaleSuccess() async {
        movieRepositoryMock.movieEntity = .success(EntityProvider.makePage(totalPages: 5))
        
        interactor.fetchMovies(genreId: 1)
        interactor.fetchMovies(genreId: 2)
        await waitUntil(view.movieState == .success)
        
        #expect(presenter.numberOfMovies == 1)
    }
    
    @Test func fetchMovies_newGenreWhileFetching_dropsStaleFailure() async {
        movieRepositoryMock.movieEntity = .failure(NetworkError.invalidResponse)
        
        interactor.fetchMovies(genreId: 1)
        interactor.fetchMovies(genreId: 2)
        await waitUntil(view.movieState != nil && view.movieState != .loading)
        
        #expect(view.movieState == .error(message: NetworkError.invalidResponse.errorMessage))
    }
}

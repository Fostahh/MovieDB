//
//  ListMoviePresenterTests.swift
//  MovieDB
//
//  Created by Mohammad Azri Khairuddin on 03/07/26.
//

import Foundation
import Testing
@testable import MovieDB
@testable import MovieDBDataLayer

@MainActor
struct ListMoviePresenterTests {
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
    
    // MARK: - Genres
    @Test func fetchGenres_success_withData() {
        presenter.didSucceedFetchGenres(genres: [GenreEntity(id: 1, name: "Action")])
        
        #expect(view.genreState == .success)
        #expect(presenter.numberOfGenres == 2)
    }
    
    @Test func fetchGenres_success_withEmptyData() {
        presenter.didSucceedFetchGenres(genres: [])
        
        #expect(view.genreState == .success)
        #expect(presenter.numberOfGenres == 1)
    }
    
    @Test func fetchGenres_error() {
        presenter.didFailedFetchGenres(message: "boom")
        
        #expect(view.genreState == .error(message: "boom"))
        #expect(presenter.numberOfGenres == 0)
    }
    
    // MARK: - Movies
    @Test func fetchMovies_success_withData() {
        presenter.didSucceedFetchMovies(movies: [EntityProvider.makeMovie()], isNewGenre: true)
        
        #expect(view.movieState == .success)
        #expect(presenter.numberOfMovies == 1)
        #expect(view.isLoadingFooter == false)
    }
    
    @Test func fetchMovies_success_withEmptyData() {
        presenter.didSucceedFetchMovies(movies: [], isNewGenre: true)
        
        #expect(view.movieState == .empty)
        #expect(presenter.numberOfMovies == 0)
    }
    
    @Test func fetchMovies_error_withNoMoviesLoaded() {
        presenter.didFailedFetchMovies(message: "boom")
        
        #expect(view.movieState == .error(message: "boom"))
        #expect(presenter.numberOfMovies == 0)
    }
    
    @Test func fetchMovies_error_withMoviesAlreadyLoaded_keepsListAndShowsToast() {
        presenter.didSucceedFetchMovies(movies: [EntityProvider.makeMovie()], isNewGenre: true)
        
        presenter.didFailedFetchMovies(message: "boom")
        
        #expect(view.movieState == .success)
        #expect(view.errorMessage == "boom")
        #expect(presenter.numberOfMovies == 1)
    }
    
    // MARK: - Combined
    @Test func viewDidLoad_fetchGenres_fetchMovies_success_withEntityExist() async throws {
        // Setup
        movieRepositoryMock.genreEntity = .success([GenreEntity(id: 1, name: "Action")])
        movieRepositoryMock.movieEntity = .success(
            MoviePageEntity(
                movies: [EntityProvider.makeMovie()],
                page: 1,
                totalPages: 5
            )
        )
        
        // Run
        presenter.viewDidLoad()
        await waitUntil(view.genreState == .success && view.movieState == .success)
        
        // Expectation
        #expect(view.genreState == .success)
        #expect(view.movieState == .success)
        #expect(presenter.numberOfGenres == 2)
        #expect(presenter.numberOfMovies == 1)
    }
    
    @Test func fetchGenres_error_fetchMovies_error() {
        presenter.didFailedFetchGenres(message: "genre boom")
        presenter.didFailedFetchMovies(message: "movie boom")
        
        #expect(view.genreState == .error(message: "genre boom"))
        #expect(view.movieState == .error(message: "movie boom"))
        #expect(presenter.numberOfGenres == 0)
        #expect(presenter.numberOfMovies == 0)
    }
    
    // MARK: - Pagination
    @Test func fetchMovies_success_nextPage_appends() {
        presenter.didSucceedFetchMovies(movies: [EntityProvider.makeMovie(id: 1)], isNewGenre: true)
        presenter.didSucceedFetchMovies(movies: [EntityProvider.makeMovie(id: 2)], isNewGenre: false)
        
        #expect(presenter.numberOfMovies == 2)
    }
    
    @Test func fetchMoreMoviesIfNeeded_whileLoading_doesNothing() {
        presenter.fetchMoreMoviesIfNeeded(currentRow: 0)
        
        #expect(view.isLoadingFooter == false)
    }
    
    @Test func fetchMoreMoviesIfNeeded_belowThreshold_doesNothing() {
        let movies = (1...6).map { EntityProvider.makeMovie(id: $0) }
        presenter.didSucceedFetchMovies(movies: movies, isNewGenre: true)
        
        presenter.fetchMoreMoviesIfNeeded(currentRow: 0)
        
        #expect(view.isLoadingFooter == false)
    }
    
    @Test func fetchMoreMoviesIfNeeded_atThreshold_showsFooterAndFetches() {
        let movies = (1...6).map { EntityProvider.makeMovie(id: $0) }
        presenter.didSucceedFetchMovies(movies: movies, isNewGenre: true)
        
        presenter.fetchMoreMoviesIfNeeded(currentRow: movies.count - Constant.movieFetchThreshold)
        
        #expect(view.isLoadingFooter)
    }
    
    @Test func didReachEndOfMovies_showsToastAndStopsPrefetching() {
        let movies = (1...6).map { EntityProvider.makeMovie(id: $0) }
        presenter.didSucceedFetchMovies(movies: movies, isNewGenre: true)
        
        presenter.didReachEndOfMovies()
        
        #expect(view.isNoMoreMovies)
        #expect(view.isLoadingFooter == false)
        
        presenter.fetchMoreMoviesIfNeeded(currentRow: 5)
        #expect(view.isLoadingFooter == false) // hasReachedEnd blocks further prefetch
    }
    
    // MARK: - Genre Selection
    @Test func didSelectGenre_whileGenresLoading_doesNothing() {
        presenter.didSelectGenre(at: 0)
        
        #expect(view.movieState == nil)
        #expect(presenter.numberOfGenres == Constant.skeletonGenre)
    }
    
    @Test func didSelectGenre_sameGenre_doesNothing() {
        presenter.didSucceedFetchGenres(genres: [GenreEntity(id: 1, name: "Action")])
        
        presenter.didSelectGenre(at: 0)
        
        #expect(view.movieState == nil)
    }
    
    @Test func didSelectGenre_newGenre_refetchesMovies() {
        presenter.didSucceedFetchGenres(genres: [GenreEntity(id: 1, name: "Action")])
        
        presenter.didSelectGenre(at: 1)
        
        #expect(view.movieState == .loading)
        #expect(presenter.numberOfMovies == Constant.skeletonMovie)
    }
    
    // MARK: - Movie Selection
    @Test func didSelectMovie_whileMoviesLoading_doesNotRoute() {
        #expect(presenter.numberOfMovies == Constant.skeletonMovie)
        
        presenter.didSelectMovie(at: 0)
        
        #expect(router.isNavigatingToDetail == false)
    }
    
    @Test func didSelectMovie_withNilId_doesNotRoute() {
        presenter.didSucceedFetchMovies(movies: [EntityProvider.makeMovie(id: nil)], isNewGenre: true)
        
        presenter.didSelectMovie(at: 0)
        
        #expect(router.isNavigatingToDetail == false)
    }
    
    @Test func didSelectMovie_success_routesToDetail() {
        presenter.didSucceedFetchMovies(movies: [EntityProvider.makeMovie(id: 7)], isNewGenre: true)
        
        presenter.didSelectMovie(at: 0)
        
        #expect(router.isNavigatingToDetail)
        #expect(router.movieId == 7)
    }
    
    // MARK: - Refresh
    @Test func refreshGenre_onlyRetriesFromErrorState() {
        presenter.refreshGenre()
        #expect(view.genreState == nil)
        
        presenter.didFailedFetchGenres(message: "boom")
        presenter.refreshGenre()
        
        #expect(view.genreState == .loading)
    }
    
    @Test func refreshMovie_onlyRetriesFromErrorState() {
        presenter.refreshMovie()
        #expect(view.movieState == nil)
        
        presenter.didFailedFetchMovies(message: "boom")
        presenter.refreshMovie()
        
        #expect(view.movieState == .loading)
    }
    
    // MARK: - Cell States
    @Test func cellForItemAt_loadingThenSuccess() {
        if case .loading = presenter.cellForItemAt(0) {} else {
            Issue.record("Expected .loading before genres arrive")
        }
        
        presenter.didSucceedFetchGenres(genres: [GenreEntity(id: 1, name: "Action")])
        
        if case .success(let genre) = presenter.cellForItemAt(0) {
            #expect(genre.name == Constant.genreAll)
        } else {
            Issue.record("Expected .success after genres arrive")
        }
    }
    
    @Test func cellForRowAt_loadingThenSuccess_buildsPosterURL() {
        if case .loading = presenter.cellForRowAt(0) {} else {
            Issue.record("Expected .loading before movies arrive")
        }
        
        presenter.didSucceedFetchMovies(movies: [EntityProvider.makeMovie()], isNewGenre: true)
        
        if case .success(let movie) = presenter.cellForRowAt(0) {
            #expect(movie.title == "Title")
            #expect(movie.posterPathURL?.absoluteString == "https://image.example.com/w500/poster.jpg")
        } else {
            Issue.record("Expected .success after movies arrive")
        }
    }
    
    
}

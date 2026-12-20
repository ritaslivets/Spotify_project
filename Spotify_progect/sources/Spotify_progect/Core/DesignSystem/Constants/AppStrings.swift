//
//  AppStrings.swift
//  Spotify_progect
//
//  Created by Slivets Margarita on 20.12.26.
//

import Foundation

enum AppStrings {
    enum Common {
        static let cancel = "Отмена"
        static let create = "Создать"
        static let delete = "Удалить"
        static let loading = "Загрузка..."
        static let errorTitle = "Ошибка"
        static let systemOwnerId = "system"
    }
    
    enum Tabs {
        static let home = "Главная"
        static let search = "Поиск"
        static let library = "Медиатека"
        static let profile = "Профиль"
    }
    
    enum Auth {
        static let loginTitle = "Миллионы треков.\nБесплатно в Spotify."
        static let registerTitle = "Создать аккаунт"
        static let namePlaceholder = "Как вас зовут?"
        static let emailPlaceholder = "Электронная почта"
        static let passwordPlaceholder = "Пароль"
        static let registerPasswordPlaceholder = "Пароль (минимум 6 символов)"
        static let loginButton = "Войти"
        static let registerButton = "Зарегистрироваться"
        static let noAccountPrompt = "Нет аккаунта? Зарегистрироваться"
        
        // Валидация и ошибки
        static let emptyCredentialsError = "Введите email и пароль"
        static let emptyNameError = "Введите ваше имя"
        static let emptyEmailError = "Введите корректный email"
        static let shortPasswordError = "Пароль должен содержать минимум 6 символов"
        static let userNotFoundError = "Пользователь не найден. Пожалуйста, войдите в аккаунт."
        static let invalidProfileError = "Не удалось загрузить данные профиля."
        static let defaultUserName = "Слушатель"
        static let defaultSubscription = "Spotify Free"
        static let premiumSubscription = "Spotify Premium"
    }
    
    enum Home {
        static let title = "Главная"
        static let playlistsSection = "Подборки для вас"
        static let tracksSection = "Рекомендации и новинки"
    }
    
    enum Search {
        static let title = "Поиск"
        static let placeholder = "Треки, артисты или жанры"
        static let allGenres = "Все"
        static let genres = ["Все", "Pop", "Rock", "Hip-Hop", "Electronic"]
    }
    
    enum Library {
        static let title = "Медиатека"
        static let favorites = "Любимые"
        static let playlists = "Плейлисты"
        static let downloaded = "Скачанные"
        static let history = "История"
        
        static let emptyFavorites = "У вас пока нет любимых треков.\nНажмите на сердечко, чтобы добавить."
        static let emptyPlaylists = "Плейлистов пока нет.\nНажмите +, чтобы создать свой."
        static let emptyDownloaded = "Нет скачанных треков.\nНажмите на иконку загрузки рядом с треком."
        static let emptyHistory = "История прослушивания пуста."
        
        static let newPlaylistTitle = "Новый плейлист"
        static let newPlaylistMessage = "Введите название и описание"
        static let playlistNamePlaceholder = "Название плейлиста"
        static let playlistDescPlaceholder = "Описание (необязательно)"
        static let tracksCountPrefix = "Треков: "
    }
    
    enum Profile {
        static let title = "Профиль"
        static let currentSubscription = "Текущая подписка"
        static let audioQuality = "Качество аудио"
        static let qualityItems = ["Низкое", "Обычное", "Высокое"]
        static let darkTheme = "Темная тема"
        static let logoutButton = "Выйти из аккаунта"
    }
    
    enum Player {
        static let nowPlaying = "СЕЙЧАС ИГРАЕТ"
        static let zeroTime = "00:00"
        static let addToPlaylist = "Добавить в плейлист"
        static let downloadOffline = "Скачать для офлайна"
        static let removeDownloaded = "Удалить из скачанных"
    }
    
    enum AudioQualityLabels {
        static let low = "Низкое (96 кбит/с)"
        static let normal = "Обычное (160 кбит/с)"
        static let high = "Высокое (320 кбит/с)"
    }
}

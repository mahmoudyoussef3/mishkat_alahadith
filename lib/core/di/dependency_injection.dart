import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dio/dio.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:get_it/get_it.dart';

import 'package:mishkat_almasabih/core/networking/api_service.dart';
import 'package:mishkat_almasabih/features/hadith_details/domain/usecases/get_book_hadith_use_case.dart';
import 'package:mishkat_almasabih/features/hadith_details/presentation/logic/book_hadith_link/book_hadith_link_cubit.dart';
import 'package:mishkat_almasabih/features/hadith_details/presentation/logic/hadith_reader_cubit.dart';
import 'package:mishkat_almasabih/core/networking/caching_helper.dart';
import 'package:mishkat_almasabih/core/networking/categories_api_service.dart';
import 'package:mishkat_almasabih/core/networking/dio_factory.dart';
import 'package:mishkat_almasabih/core/data/datasources/hadeethenc_datasource.dart';
import 'package:mishkat_almasabih/core/networking/network_info.dart';
import 'package:mishkat_almasabih/core/storage/token_storage.dart';
import 'package:mishkat_almasabih/features/azkar/data/datasources/azkar_audio_cache_datasource.dart';
import 'package:mishkat_almasabih/features/azkar/data/datasources/azkar_audio_player_datasource.dart';
import 'package:mishkat_almasabih/features/azkar/data/datasources/azkar_catalog_local_datasource.dart';
import 'package:mishkat_almasabih/features/azkar/data/datasources/azkar_preferences_local_datasource.dart';
import 'package:mishkat_almasabih/features/azkar/data/repos/azkar_audio_repo_impl.dart';
import 'package:mishkat_almasabih/features/azkar/data/repos/azkar_repo_impl.dart';
import 'package:mishkat_almasabih/features/azkar/domain/repos/azkar_audio_repo.dart';
import 'package:mishkat_almasabih/features/azkar/domain/repos/azkar_repo.dart';
import 'package:mishkat_almasabih/features/azkar/domain/usecases/get_azkar_catalog_use_case.dart';
import 'package:mishkat_almasabih/features/azkar/domain/usecases/get_azkar_settings_use_case.dart';
import 'package:mishkat_almasabih/features/azkar/domain/usecases/get_favorite_azkar_use_case.dart';
import 'package:mishkat_almasabih/features/azkar/domain/usecases/get_suggested_azkar_use_case.dart';
import 'package:mishkat_almasabih/features/azkar/domain/usecases/get_today_azkar_progress_use_case.dart';
import 'package:mishkat_almasabih/features/azkar/domain/usecases/last_azkar_audio_use_cases.dart';
import 'package:mishkat_almasabih/features/azkar/domain/usecases/pause_azkar_audio_use_case.dart';
import 'package:mishkat_almasabih/features/azkar/domain/usecases/play_azkar_audio_use_case.dart';
import 'package:mishkat_almasabih/features/azkar/domain/usecases/prepare_azkar_audio_use_case.dart';
import 'package:mishkat_almasabih/features/azkar/domain/usecases/reset_azkar_category_use_case.dart';
import 'package:mishkat_almasabih/features/azkar/domain/usecases/resume_azkar_audio_use_case.dart';
import 'package:mishkat_almasabih/features/azkar/domain/usecases/save_azkar_settings_use_case.dart';
import 'package:mishkat_almasabih/features/azkar/domain/usecases/search_azkar_use_case.dart';
import 'package:mishkat_almasabih/features/azkar/domain/usecases/set_zikr_count_use_case.dart';
import 'package:mishkat_almasabih/features/azkar/domain/usecases/stand_by_azkar_audio_use_case.dart';
import 'package:mishkat_almasabih/features/azkar/domain/usecases/stop_azkar_audio_use_case.dart';
import 'package:mishkat_almasabih/features/azkar/domain/usecases/toggle_favorite_azkar_use_case.dart';
import 'package:mishkat_almasabih/features/azkar/domain/usecases/watch_azkar_audio_commands_use_case.dart';
import 'package:mishkat_almasabih/features/azkar/domain/usecases/watch_azkar_audio_taken_over_use_case.dart';
import 'package:mishkat_almasabih/features/azkar/domain/usecases/watch_azkar_playback_use_case.dart';
import 'package:mishkat_almasabih/features/azkar/presentation/logic/azkar_audio/azkar_audio_cubit.dart';
import 'package:mishkat_almasabih/features/azkar/presentation/logic/azkar_home/azkar_home_cubit.dart';
import 'package:mishkat_almasabih/features/azkar/presentation/logic/azkar_reader/azkar_reader_cubit.dart';
import 'package:mishkat_almasabih/features/ahadith/data/repos/ahadith_repo_impl.dart';
import 'package:mishkat_almasabih/features/ahadith/domain/repos/ahadith_repo.dart';
import 'package:mishkat_almasabih/features/ahadith/domain/usecases/cache_chapter_ahadith_use_case.dart';
import 'package:mishkat_almasabih/features/ahadith/domain/usecases/get_arbain_ahadith_use_case.dart';
import 'package:mishkat_almasabih/features/ahadith/domain/usecases/get_cached_chapter_ahadith_use_case.dart';
import 'package:mishkat_almasabih/features/ahadith/domain/usecases/get_chapter_ahadith_page_use_case.dart';
import 'package:mishkat_almasabih/features/ahadith/domain/usecases/get_local_ahadith_use_case.dart';
import 'package:mishkat_almasabih/features/ahadith/presentation/logic/cubit/ahadiths_cubit.dart';
import 'package:mishkat_almasabih/features/ahadith_categories/data/datasources/categories_datasource.dart';
import 'package:mishkat_almasabih/features/ahadith_categories/data/repos/categories_repository_impl.dart';
import 'package:mishkat_almasabih/features/ahadith_categories/domain/repos/categories_repository.dart';
import 'package:mishkat_almasabih/features/ahadith_categories/domain/usecases/get_ahadith_by_category_use_case.dart';
import 'package:mishkat_almasabih/features/ahadith_categories/domain/usecases/get_cached_hadith_details_use_case.dart';
import 'package:mishkat_almasabih/features/ahadith_categories/domain/usecases/get_categories_use_case.dart';
import 'package:mishkat_almasabih/features/ahadith_categories/domain/usecases/get_hadith_details_use_case.dart';
import 'package:mishkat_almasabih/features/ahadith_categories/presentation/logic/categories/categories_cubit.dart';
import 'package:mishkat_almasabih/features/ahadith_categories/presentation/logic/hadith_by_category/ahadith_by_category_cubit.dart';
import 'package:mishkat_almasabih/features/ahadith_categories/presentation/logic/hadith_details/hadith_by_category_details_cubit.dart';
import 'package:mishkat_almasabih/features/authentication/login/data/datasources/google_auth_datasource.dart';
import 'package:mishkat_almasabih/features/authentication/login/data/repos/login_repo_impl.dart';
import 'package:mishkat_almasabih/features/authentication/login/domain/repos/login_repo.dart';
import 'package:mishkat_almasabih/features/authentication/login/domain/usecases/google_login_use_case.dart';
import 'package:mishkat_almasabih/features/authentication/login/domain/usecases/login_use_case.dart';
import 'package:mishkat_almasabih/features/authentication/login/presentation/logic/cubit/login_cubit.dart';
import 'package:mishkat_almasabih/features/authentication/session/data/repos/session_repo_impl.dart';
import 'package:mishkat_almasabih/features/authentication/session/domain/repos/session_repo.dart';
import 'package:mishkat_almasabih/features/authentication/session/domain/usecases/is_signed_in_use_case.dart';
import 'package:mishkat_almasabih/features/authentication/session/domain/usecases/sign_out_use_case.dart';
import 'package:mishkat_almasabih/features/authentication/session/presentation/logic/session_cubit.dart';
import 'package:mishkat_almasabih/features/authentication/signup/data/repos/signup_repo_impl.dart';
import 'package:mishkat_almasabih/features/authentication/signup/domain/repos/signup_repo.dart';
import 'package:mishkat_almasabih/features/authentication/signup/domain/usecases/signup_use_case.dart';
import 'package:mishkat_almasabih/features/authentication/signup/presentation/logic/signup_cubit.dart';
import 'package:mishkat_almasabih/features/bookmark/data/repos/bookmark_repo_impl.dart';
import 'package:mishkat_almasabih/features/bookmark/data/repos/saved_books_repo_impl.dart';
import 'package:mishkat_almasabih/features/bookmark/domain/repos/saved_books_repo.dart';
import 'package:mishkat_almasabih/features/bookmark/domain/usecases/saved_books_use_cases.dart';
import 'package:mishkat_almasabih/features/bookmark/presentation/logic/saved_library/book_save_cubit.dart';
import 'package:mishkat_almasabih/features/bookmark/presentation/logic/saved_library/saved_library_cubit.dart';
import 'package:mishkat_almasabih/features/bookmark/domain/repos/bookmark_repo.dart';
import 'package:mishkat_almasabih/features/bookmark/domain/usecases/add_bookmark_use_case.dart';
import 'package:mishkat_almasabih/features/bookmark/domain/usecases/delete_bookmark_use_case.dart';
import 'package:mishkat_almasabih/features/bookmark/domain/usecases/get_bookmark_collections_use_case.dart';
import 'package:mishkat_almasabih/features/bookmark/domain/usecases/get_bookmarks_use_case.dart';
import 'package:mishkat_almasabih/features/bookmark/domain/usecases/get_cached_bookmark_collections_use_case.dart';
import 'package:mishkat_almasabih/features/bookmark/domain/usecases/get_cached_bookmarks_use_case.dart';
import 'package:mishkat_almasabih/features/bookmark/presentation/logic/add_bookmark/add_cubit_cubit.dart';
import 'package:mishkat_almasabih/features/bookmark/presentation/logic/collections/get_collections_bookmark_cubit.dart';
import 'package:mishkat_almasabih/features/bookmark/presentation/logic/delete_bookmark/delete_cubit_cubit.dart';
import 'package:mishkat_almasabih/features/bookmark/presentation/logic/get_bookmarks/user_bookmarks_cubit.dart';
import 'package:mishkat_almasabih/features/chapters/data/repos/chapters_repo_impl.dart';
import 'package:mishkat_almasabih/features/chapters/domain/repos/chapters_repo.dart';
import 'package:mishkat_almasabih/features/chapters/domain/usecases/get_book_chapters_use_case.dart';
import 'package:mishkat_almasabih/features/chapters/domain/usecases/get_last_read_chapter_use_case.dart';
import 'package:mishkat_almasabih/features/chapters/domain/usecases/save_last_read_chapter_use_case.dart';
import 'package:mishkat_almasabih/features/chapters/data/datasources/chapters_progress_local_datasource.dart';
import 'package:mishkat_almasabih/features/chapters/domain/usecases/get_cached_book_chapters_use_case.dart';
import 'package:mishkat_almasabih/features/chapters/presentation/logic/cubit/chapters_cubit.dart';
import 'package:mishkat_almasabih/features/hadith_analysis/data/repos/hadith_analysis_repo_impl.dart';
import 'package:mishkat_almasabih/features/hadith_analysis/domain/repos/hadith_analysis_repo.dart';
import 'package:mishkat_almasabih/features/hadith_analysis/domain/usecases/analyze_hadith_use_case.dart';
import 'package:mishkat_almasabih/features/hadith_analysis/presentation/logic/cubit/hadith_analysis_cubit.dart';
import 'package:mishkat_almasabih/features/hadith_daily/data/datasources/daily_hadith_local_datasource.dart';
import 'package:mishkat_almasabih/features/hadith_daily/data/repos/daily_hadith_repo_impl.dart';
import 'package:mishkat_almasabih/features/hadith_daily/domain/repos/daily_hadith_repo.dart';
import 'package:mishkat_almasabih/features/hadith_daily/domain/usecases/fetch_daily_hadith_use_case.dart';
import 'package:mishkat_almasabih/features/hadith_daily/domain/usecases/get_saved_daily_hadith_use_case.dart';
import 'package:mishkat_almasabih/features/hadith_daily/presentation/logic/daily_hadith_cubit.dart';
import 'package:mishkat_almasabih/features/hadith_daily/data/datasources/daily_hadith_reminder_datasource.dart';
import 'package:mishkat_almasabih/features/hadith_daily/data/repos/daily_hadith_notification_repo_impl.dart';
import 'package:mishkat_almasabih/features/hadith_daily/domain/repos/daily_hadith_notification_repo.dart';
import 'package:mishkat_almasabih/features/hadith_daily/domain/usecases/get_daily_hadith_for_day_use_case.dart';
import 'package:mishkat_almasabih/features/hadith_daily/domain/usecases/get_daily_hadith_notification_enabled_use_case.dart';
import 'package:mishkat_almasabih/features/hadith_daily/domain/usecases/schedule_daily_hadith_reminders_use_case.dart';
import 'package:mishkat_almasabih/features/hadith_daily/domain/usecases/set_daily_hadith_notification_enabled_use_case.dart';
import 'package:mishkat_almasabih/features/hadith_daily/domain/usecases/sync_daily_hadith_use_case.dart';
import 'package:mishkat_almasabih/features/hadith_daily/presentation/logic/daily_hadith_notification_cubit.dart';
import 'package:mishkat_almasabih/features/library/data/repos/library_repo_impl.dart';
import 'package:mishkat_almasabih/features/library/domain/repos/library_repo.dart';
import 'package:mishkat_almasabih/features/library/domain/usecases/get_cached_category_books_use_case.dart';
import 'package:mishkat_almasabih/features/library/domain/usecases/get_cached_library_statistics_use_case.dart';
import 'package:mishkat_almasabih/features/library/domain/usecases/get_category_books_use_case.dart';
import 'package:mishkat_almasabih/features/library/domain/usecases/get_library_statistics_use_case.dart';
import 'package:mishkat_almasabih/features/library/presentation/logic/book_data/book_data_cubit.dart';
import 'package:mishkat_almasabih/features/library/presentation/logic/library_statistics/get_library_statistics_cubit.dart';
import 'package:mishkat_almasabih/features/navigation/data/repos/navigation_repo_impl.dart';
import 'package:mishkat_almasabih/features/navigation/domain/repos/navigation_repo.dart';
import 'package:mishkat_almasabih/features/navigation/domain/usecases/get_cached_hadith_navigation_use_case.dart';
import 'package:mishkat_almasabih/features/navigation/domain/usecases/get_hadith_navigation_use_case.dart';
import 'package:mishkat_almasabih/features/navigation/domain/usecases/get_local_hadith_navigation_use_case.dart';
import 'package:mishkat_almasabih/features/navigation/presentation/logic/local/local_hadith_navigation_cubit.dart';
import 'package:mishkat_almasabih/features/navigation/presentation/logic/remote/navigation_cubit.dart';
import 'package:mishkat_almasabih/features/onboarding/data/datasources/onboarding_local_datasource.dart';
import 'package:mishkat_almasabih/features/onboarding/data/repos/onboarding_repo_impl.dart';
import 'package:mishkat_almasabih/features/onboarding/domain/repos/onboarding_repo.dart';
import 'package:mishkat_almasabih/features/onboarding/domain/usecases/complete_onboarding_use_case.dart';
import 'package:mishkat_almasabih/features/onboarding/domain/usecases/is_first_launch_use_case.dart';
import 'package:mishkat_almasabih/features/onboarding/presentation/logic/onboarding_cubit.dart';
import 'package:mishkat_almasabih/features/theme/data/datasources/theme_local_datasource.dart';
import 'package:mishkat_almasabih/features/theme/data/repos/theme_repo_impl.dart';
import 'package:mishkat_almasabih/features/theme/domain/repos/theme_repo.dart';
import 'package:mishkat_almasabih/features/theme/domain/usecases/get_theme_mode_use_case.dart';
import 'package:mishkat_almasabih/features/theme/domain/usecases/save_theme_mode_use_case.dart';
import 'package:mishkat_almasabih/features/theme/presentation/logic/theme_cubit.dart';
import 'package:mishkat_almasabih/features/reading_preferences/data/datasources/reading_preferences_local_datasource.dart';
import 'package:mishkat_almasabih/features/reading_preferences/data/repos/reading_preferences_repo_impl.dart';
import 'package:mishkat_almasabih/features/reading_preferences/domain/repos/reading_preferences_repo.dart';
import 'package:mishkat_almasabih/features/reading_preferences/domain/usecases/get_hadith_font_scale_use_case.dart';
import 'package:mishkat_almasabih/features/reading_preferences/domain/usecases/save_hadith_font_scale_use_case.dart';
import 'package:mishkat_almasabih/features/reading_preferences/presentation/logic/hadith_font_scale_cubit.dart';
import 'package:mishkat_almasabih/features/read_aloud/data/datasources/read_aloud_settings_local_datasource.dart';
import 'package:mishkat_almasabih/features/read_aloud/data/datasources/text_to_speech_datasource.dart';
import 'package:mishkat_almasabih/features/read_aloud/data/repos/read_aloud_repo_impl.dart';
import 'package:mishkat_almasabih/features/read_aloud/domain/repos/read_aloud_repo.dart';
import 'package:mishkat_almasabih/features/read_aloud/domain/usecases/build_hadith_speech_track_use_case.dart';
import 'package:mishkat_almasabih/features/read_aloud/domain/usecases/export_hadith_audio_use_case.dart';
import 'package:mishkat_almasabih/features/read_aloud/domain/usecases/get_read_aloud_settings_use_case.dart';
import 'package:mishkat_almasabih/features/read_aloud/domain/usecases/inspect_speech_engine_use_case.dart';
import 'package:mishkat_almasabih/features/read_aloud/domain/usecases/pause_speech_use_case.dart';
import 'package:mishkat_almasabih/features/read_aloud/domain/usecases/prepare_speech_use_case.dart';
import 'package:mishkat_almasabih/features/read_aloud/domain/usecases/resume_speech_use_case.dart';
import 'package:mishkat_almasabih/features/read_aloud/domain/usecases/save_read_aloud_settings_use_case.dart';
import 'package:mishkat_almasabih/features/read_aloud/domain/usecases/speak_text_use_case.dart';
import 'package:mishkat_almasabih/features/read_aloud/domain/usecases/stop_speech_use_case.dart';
import 'package:mishkat_almasabih/features/read_aloud/domain/usecases/watch_read_aloud_settings_use_case.dart';
import 'package:mishkat_almasabih/features/read_aloud/domain/usecases/watch_speech_events_use_case.dart';
import 'package:mishkat_almasabih/features/read_aloud/presentation/logic/read_aloud_cubit.dart';
import 'package:mishkat_almasabih/features/read_aloud/presentation/logic/read_aloud_settings_cubit.dart';
import 'package:mishkat_almasabih/features/prayer_times/data/datasources/device_location_datasource.dart';
import 'package:mishkat_almasabih/features/prayer_times/data/datasources/prayer_location_local_datasource.dart';
import 'package:mishkat_almasabih/core/prayer/prayer_times_calculator.dart';
import 'package:mishkat_almasabih/features/prayer_times/data/repos/prayer_times_repo_impl.dart';
import 'package:mishkat_almasabih/features/prayer_times/data/repos/prayer_notifications_repo_impl.dart';
import 'package:mishkat_almasabih/features/prayer_times/domain/repos/prayer_notifications_repo.dart';
import 'package:mishkat_almasabih/features/prayer_times/domain/usecases/get_prayer_notification_settings_use_case.dart';
import 'package:mishkat_almasabih/features/prayer_times/domain/usecases/open_battery_optimization_settings_use_case.dart';
import 'package:mishkat_almasabih/features/prayer_times/domain/usecases/set_prayer_notifications_enabled_use_case.dart';
import 'package:mishkat_almasabih/features/prayer_times/presentation/logic/notifications/prayer_notifications_cubit.dart';
import 'package:mishkat_almasabih/features/prayer_times/domain/usecases/get_prayer_pre_reminder_enabled_use_case.dart';
import 'package:mishkat_almasabih/features/prayer_times/domain/usecases/set_prayer_pre_reminder_enabled_use_case.dart';
import 'package:mishkat_almasabih/features/prayer_times/presentation/logic/notifications/prayer_pre_reminder_cubit.dart';
import 'package:mishkat_almasabih/features/prayer_times/domain/repos/prayer_times_repo.dart';
import 'package:mishkat_almasabih/features/prayer_times/domain/usecases/calculate_prayer_times_use_case.dart';
import 'package:mishkat_almasabih/features/prayer_times/domain/usecases/get_device_position_use_case.dart';
import 'package:mishkat_almasabih/features/prayer_times/domain/usecases/get_next_prayer_use_case.dart';
import 'package:mishkat_almasabih/features/prayer_times/domain/usecases/get_previous_prayer_use_case.dart';
import 'package:mishkat_almasabih/features/prayer_times/domain/usecases/get_saved_prayer_location_use_case.dart';
import 'package:mishkat_almasabih/features/prayer_times/domain/usecases/refresh_prayer_home_widget_use_case.dart';
import 'package:mishkat_almasabih/features/prayer_times/domain/usecases/request_location_access_use_case.dart';
import 'package:mishkat_almasabih/features/prayer_times/domain/usecases/reschedule_prayer_notifications_use_case.dart';
import 'package:mishkat_almasabih/features/prayer_times/domain/usecases/save_prayer_location_use_case.dart';
import 'package:mishkat_almasabih/features/prayer_times/presentation/logic/prayer_times_cubit.dart';
import 'package:mishkat_almasabih/features/profile/data/repos/profile_repo_impl.dart';
import 'package:mishkat_almasabih/features/profile/domain/repos/profile_repo.dart';
import 'package:mishkat_almasabih/features/profile/domain/usecases/get_cached_profile_use_case.dart';
import 'package:mishkat_almasabih/features/profile/domain/usecases/get_profile_use_case.dart';
import 'package:mishkat_almasabih/features/profile/domain/usecases/get_user_stats_use_case.dart';
import 'package:mishkat_almasabih/features/profile/domain/usecases/update_profile_use_case.dart';
import 'package:mishkat_almasabih/features/profile/presentation/logic/edit_profile/edit_profile_cubit.dart';
import 'package:mishkat_almasabih/features/profile/presentation/logic/profile/profile_cubit.dart';
import 'package:mishkat_almasabih/features/profile/presentation/logic/user_stats/user_stats_cubit.dart';
import 'package:mishkat_almasabih/features/qiblah_finder/data/repos/qiblah_repo_impl.dart';
import 'package:mishkat_almasabih/features/qiblah_finder/domain/repos/qiblah_repo.dart';
import 'package:mishkat_almasabih/features/qiblah_finder/domain/usecases/check_qiblah_readiness_use_case.dart';
import 'package:mishkat_almasabih/features/qiblah_finder/domain/usecases/dispose_qiblah_compass_use_case.dart';
import 'package:mishkat_almasabih/features/qiblah_finder/presentation/logic/qiblah_cubit.dart';
import 'package:mishkat_almasabih/features/ramadan_tasks/data/datasources/ramadan_config_remote_datasource.dart';
import 'package:mishkat_almasabih/features/ramadan_tasks/data/datasources/ramadan_tasks_local_datasource.dart';
import 'package:mishkat_almasabih/features/ramadan_tasks/data/repos/ramadan_config_repository_impl.dart';
import 'package:mishkat_almasabih/features/ramadan_tasks/data/repos/ramadan_tasks_repository_impl.dart';
import 'package:mishkat_almasabih/features/ramadan_tasks/domain/repos/ramadan_config_repository.dart';
import 'package:mishkat_almasabih/features/ramadan_tasks/domain/repos/ramadan_tasks_repository.dart';
import 'package:mishkat_almasabih/features/ramadan_tasks/domain/usecases/add_task.dart';
import 'package:mishkat_almasabih/features/ramadan_tasks/domain/usecases/compute_progress.dart';
import 'package:mishkat_almasabih/features/ramadan_tasks/domain/usecases/delete_task.dart';
import 'package:mishkat_almasabih/features/ramadan_tasks/domain/usecases/ensure_daily_reset.dart';
import 'package:mishkat_almasabih/features/ramadan_tasks/domain/usecases/get_ramadan_calendar_use_case.dart';
import 'package:mishkat_almasabih/features/ramadan_tasks/domain/usecases/get_tasks.dart';
import 'package:mishkat_almasabih/features/ramadan_tasks/domain/usecases/initialize_ramadan_config_use_case.dart';
import 'package:mishkat_almasabih/features/ramadan_tasks/domain/usecases/toggle_daily_completion.dart';
import 'package:mishkat_almasabih/features/ramadan_tasks/domain/usecases/toggle_today_only_completion.dart';
import 'package:mishkat_almasabih/features/ramadan_tasks/domain/usecases/update_task.dart';
import 'package:mishkat_almasabih/features/ramadan_tasks/presentation/logic/ramadan_tasks_cubit.dart';
import 'package:mishkat_almasabih/features/random_ahadith/data/datasources/custom_api_service.dart';
import 'package:mishkat_almasabih/features/random_ahadith/data/repos/random_ahadith_repo_impl.dart';
import 'package:mishkat_almasabih/features/random_ahadith/domain/repos/random_ahadith_repo.dart';
import 'package:mishkat_almasabih/features/random_ahadith/domain/usecases/get_random_ahadith_use_case.dart';
import 'package:mishkat_almasabih/features/random_ahadith/domain/usecases/get_cached_random_ahadith_use_case.dart';
import 'package:mishkat_almasabih/features/random_ahadith/presentation/logic/random_ahadith_cubit.dart';
import 'package:mishkat_almasabih/features/remaining_questions/data/repos/remaining_questions_repo_impl.dart';
import 'package:mishkat_almasabih/features/remaining_questions/domain/repos/remaining_questions_repo.dart';
import 'package:mishkat_almasabih/features/remaining_questions/domain/usecases/get_remaining_questions_use_case.dart';
import 'package:mishkat_almasabih/features/remaining_questions/presentation/logic/cubit/remaining_questions_cubit.dart';
import 'package:mishkat_almasabih/features/search/enhanced_public_search/data/repos/enhanced_search_repo_impl.dart';
import 'package:mishkat_almasabih/features/search/enhanced_public_search/domain/repos/enhanced_search_repo.dart';
import 'package:mishkat_almasabih/features/search/enhanced_public_search/domain/usecases/enhanced_search_use_case.dart';
import 'package:mishkat_almasabih/features/search/enhanced_public_search/domain/usecases/get_cached_enhanced_search_use_case.dart';
import 'package:mishkat_almasabih/features/search/enhanced_public_search/presentation/logic/enhanced_search_cubit.dart';
import 'package:mishkat_almasabih/features/search/search_history/data/repos/search_history_repo_impl.dart';
import 'package:mishkat_almasabih/features/search/search_history/domain/repos/search_history_repo.dart';
import 'package:mishkat_almasabih/features/search/search_history/domain/usecases/add_search_history_entry_use_case.dart';
import 'package:mishkat_almasabih/features/search/search_history/domain/usecases/clear_search_history_use_case.dart';
import 'package:mishkat_almasabih/features/search/search_history/domain/usecases/delete_search_history_entry_use_case.dart';
import 'package:mishkat_almasabih/features/search/search_history/domain/usecases/get_search_history_use_case.dart';
import 'package:mishkat_almasabih/features/search/search_history/presentation/logic/search_history_cubit.dart';
import 'package:mishkat_almasabih/features/search_with_filters/data/repos/search_with_filters_repo_impl.dart';
import 'package:mishkat_almasabih/features/search_with_filters/domain/repos/search_with_filters_repo.dart';
import 'package:mishkat_almasabih/features/search_with_filters/domain/usecases/get_cached_filtered_search_use_case.dart';
import 'package:mishkat_almasabih/features/search_with_filters/domain/usecases/search_with_filters_use_case.dart';
import 'package:mishkat_almasabih/features/search_with_filters/presentation/logic/search_with_filters_cubit.dart';
import 'package:mishkat_almasabih/features/send_suggestion/data/datasources/suggestion_remote_datasource.dart';
import 'package:mishkat_almasabih/features/send_suggestion/data/repos/suggestion_repo_impl.dart';
import 'package:mishkat_almasabih/features/send_suggestion/domain/repos/suggestion_repo.dart';
import 'package:mishkat_almasabih/features/dashboard_widget/data/datasources/dashboard_widget_datasource.dart';
import 'package:mishkat_almasabih/features/dashboard_widget/data/datasources/quran_now_playing_datasource.dart';
import 'package:mishkat_almasabih/features/dashboard_widget/data/repos/dashboard_widget_repo_impl.dart';
import 'package:mishkat_almasabih/features/dashboard_widget/domain/repos/dashboard_widget_repo.dart';
import 'package:mishkat_almasabih/features/dashboard_widget/domain/services/dashboard_widget_sync.dart';
import 'package:mishkat_almasabih/features/daily_ayah/data/datasources/daily_ayah_reminder_datasource.dart';
import 'package:mishkat_almasabih/features/daily_ayah/data/datasources/daily_ayah_widget_datasource.dart';
import 'package:mishkat_almasabih/features/daily_ayah/data/repos/daily_ayah_repo_impl.dart';
import 'package:mishkat_almasabih/features/daily_ayah/domain/repos/daily_ayah_repo.dart';
import 'package:mishkat_almasabih/features/daily_ayah/domain/usecases/get_daily_ayah_reminder_enabled_use_case.dart';
import 'package:mishkat_almasabih/features/daily_ayah/domain/usecases/get_daily_ayahs_use_case.dart';
import 'package:mishkat_almasabih/features/daily_ayah/domain/usecases/set_daily_ayah_reminder_enabled_use_case.dart';
import 'package:mishkat_almasabih/features/daily_ayah/domain/usecases/sync_daily_ayah_use_case.dart';
import 'package:mishkat_almasabih/features/daily_ayah/presentation/logic/daily_ayah_reminder_cubit.dart';
import 'package:mishkat_almasabih/features/quran/data/datasources/quran_reading_local_datasource.dart';
import 'package:mishkat_almasabih/features/quran/data/datasources/quran_text_local_datasource.dart';
import 'package:mishkat_almasabih/features/quran/data/repos/quran_reading_repo_impl.dart';
import 'package:mishkat_almasabih/features/quran/data/repos/quran_repo_impl.dart';
import 'package:mishkat_almasabih/features/quran/data/repos/quran_search_history_repo_impl.dart';
import 'package:mishkat_almasabih/features/quran/domain/repos/quran_reading_repo.dart';
import 'package:mishkat_almasabih/features/quran/domain/repos/quran_repo.dart';
import 'package:mishkat_almasabih/features/quran/domain/repos/quran_search_history_repo.dart';
import 'package:mishkat_almasabih/features/quran/domain/usecases/filter_surahs_use_case.dart';
import 'package:mishkat_almasabih/features/quran/domain/usecases/get_ayah_details_use_case.dart';
import 'package:mishkat_almasabih/features/quran/domain/usecases/get_flowing_page_use_case.dart';
import 'package:mishkat_almasabih/features/quran/domain/usecases/get_juz_index_use_case.dart';
import 'package:mishkat_almasabih/features/quran/domain/usecases/get_last_read_use_case.dart';
import 'package:mishkat_almasabih/features/quran/domain/usecases/get_mushaf_settings_use_case.dart';
import 'package:mishkat_almasabih/features/quran/domain/usecases/get_page_info_use_case.dart';
import 'package:mishkat_almasabih/features/quran/domain/usecases/get_page_tajweed_counts_use_case.dart';
import 'package:mishkat_almasabih/features/quran/domain/usecases/get_quran_bookmarks_use_case.dart';
import 'package:mishkat_almasabih/features/quran/domain/usecases/get_surahs_use_case.dart';
import 'package:mishkat_almasabih/features/quran/domain/usecases/quran_search_history_use_case.dart';
import 'package:mishkat_almasabih/features/quran/domain/usecases/remove_quran_bookmark_use_case.dart';
import 'package:mishkat_almasabih/features/quran/domain/usecases/save_last_read_use_case.dart';
import 'package:mishkat_almasabih/features/quran/domain/usecases/save_mushaf_settings_use_case.dart';
import 'package:mishkat_almasabih/features/quran/domain/usecases/search_quran_use_case.dart';
import 'package:mishkat_almasabih/features/quran/domain/usecases/toggle_quran_bookmark_use_case.dart';
import 'package:mishkat_almasabih/features/quran/presentation/logic/audio/quran_audio_catalog_cubit.dart';
import 'package:mishkat_almasabih/features/quran/presentation/logic/ayah_details/ayah_details_cubit.dart';
import 'package:mishkat_almasabih/features/quran/presentation/logic/flowing_page/flowing_page_cubit.dart';
import 'package:mishkat_almasabih/features/quran/presentation/logic/mushaf_reader/mushaf_reader_cubit.dart';
import 'package:mishkat_almasabih/features/quran/presentation/logic/quran_index/quran_index_cubit.dart';
import 'package:mishkat_almasabih/features/quran/presentation/logic/quran_search/quran_search_cubit.dart';
import 'package:mishkat_almasabih/features/quran/data/datasources/quran_cloud_cache_local_datasource.dart';
import 'package:mishkat_almasabih/features/quran/data/datasources/quran_cloud_remote_datasource.dart';
import 'package:mishkat_almasabih/features/quran/data/datasources/quran_recitation_player_datasource.dart';
import 'package:mishkat_almasabih/features/quran/data/repos/quran_cloud_repo_impl.dart';
import 'package:mishkat_almasabih/features/quran/data/repos/quran_recitation_player_repo_impl.dart';
import 'package:mishkat_almasabih/features/quran/domain/repos/quran_cloud_repo.dart';
import 'package:mishkat_almasabih/features/quran/domain/repos/quran_recitation_player_repo.dart';
import 'package:mishkat_almasabih/features/quran/domain/usecases/filter_quran_editions_use_case.dart';
import 'package:mishkat_almasabih/features/quran/domain/usecases/get_ayah_commentary_use_case.dart';
import 'package:mishkat_almasabih/features/quran/domain/usecases/get_hizb_index_use_case.dart';
import 'package:mishkat_almasabih/features/quran/domain/usecases/get_quran_editions_use_case.dart';
import 'package:mishkat_almasabih/features/quran/domain/usecases/get_reflection_ayah_use_case.dart';
import 'package:mishkat_almasabih/features/quran/domain/usecases/get_surah_commentary_use_case.dart';
import 'package:mishkat_almasabih/features/quran/domain/usecases/load_recitation_use_case.dart';
import 'package:mishkat_almasabih/features/quran/domain/usecases/quran_study_settings_use_cases.dart';
import 'package:mishkat_almasabih/features/quran/domain/usecases/recitation_player_use_cases.dart';
import 'package:mishkat_almasabih/features/quran/domain/usecases/recitation_resume_use_cases.dart';
import 'package:mishkat_almasabih/features/quran/domain/usecases/search_quran_edition_use_case.dart';
import 'package:mishkat_almasabih/features/quran/presentation/logic/ayah_commentary/ayah_commentary_cubit.dart';
import 'package:mishkat_almasabih/features/quran/presentation/logic/hizb_index/quran_hizb_index_cubit.dart';
import 'package:mishkat_almasabih/features/quran/presentation/logic/quran_editions/quran_editions_cubit.dart';
import 'package:mishkat_almasabih/features/quran/presentation/logic/quran_search_history/quran_search_history_cubit.dart';
import 'package:mishkat_almasabih/features/quran/presentation/logic/recitation/quran_recitation_cubit.dart';
import 'package:mishkat_almasabih/features/quran/presentation/logic/reflection/quran_reflection_cubit.dart';
import 'package:mishkat_almasabih/features/quran/presentation/logic/surah_tafsir/surah_tafsir_cubit.dart';
import 'package:mishkat_almasabih/features/quran/presentation/logic/tafsir_search/quran_tafsir_search_cubit.dart';
import 'package:mishkat_almasabih/features/quran_wird/data/datasources/quran_listening_activity_datasource.dart';
import 'package:mishkat_almasabih/features/quran_wird/data/datasources/wird_progress_local_datasource.dart';
import 'package:mishkat_almasabih/features/quran_wird/data/repos/quran_listening_activity_repo_impl.dart';
import 'package:mishkat_almasabih/features/quran_wird/data/repos/wird_progress_repo_impl.dart';
import 'package:mishkat_almasabih/features/quran_wird/domain/repos/quran_listening_activity_repo.dart';
import 'package:mishkat_almasabih/features/quran_wird/domain/repos/wird_progress_repo.dart';
import 'package:mishkat_almasabih/features/quran_wird/domain/usecases/wird_progress_use_cases.dart';
import 'package:mishkat_almasabih/features/quran_wird/presentation/logic/wird_progress_cubit.dart';
import 'package:mishkat_almasabih/features/quran_wird/data/datasources/quran_wird_reminder_datasource.dart';
import 'package:mishkat_almasabih/features/quran_wird/data/repos/quran_wird_repo_impl.dart';
import 'package:mishkat_almasabih/features/quran_wird/domain/repos/quran_wird_repo.dart';
import 'package:mishkat_almasabih/features/quran_wird/domain/usecases/get_quran_wird_reminder_enabled_use_case.dart';
import 'package:mishkat_almasabih/features/quran_wird/domain/usecases/set_quran_wird_reminder_enabled_use_case.dart';
import 'package:mishkat_almasabih/features/quran_wird/domain/usecases/sync_quran_wird_reminder_use_case.dart';
import 'package:mishkat_almasabih/features/quran_wird/presentation/logic/quran_wird_reminder_cubit.dart';
import 'package:mishkat_almasabih/features/send_suggestion/domain/usecases/send_suggestion_use_case.dart';
import 'package:mishkat_almasabih/features/send_suggestion/presentation/logic/send_suggestion_cubit.dart';
import 'package:mishkat_almasabih/features/serag/data/repos/chat_history_repo_impl.dart';
import 'package:mishkat_almasabih/features/serag/data/repos/serag_repo_impl.dart';
import 'package:mishkat_almasabih/features/serag/domain/repos/chat_history_repo.dart';
import 'package:mishkat_almasabih/features/serag/domain/repos/serag_repo.dart';
import 'package:mishkat_almasabih/features/serag/domain/usecases/ask_serag_use_case.dart';
import 'package:mishkat_almasabih/features/serag/domain/usecases/clear_chat_history_use_case.dart';
import 'package:mishkat_almasabih/features/serag/domain/usecases/load_chat_history_use_case.dart';
import 'package:mishkat_almasabih/features/serag/domain/usecases/save_chat_history_use_case.dart';
import 'package:mishkat_almasabih/features/serag/presentation/logic/chat_history/chat_history_cubit.dart';
import 'package:mishkat_almasabih/features/serag/presentation/logic/serag/serag_cubit.dart';
import 'package:mishkat_almasabih/features/main_navigation/presentation/logic/main_navigation_cubit.dart';
import 'package:mishkat_almasabih/features/mini_player/presentation/logic/mini_player_placement_cubit.dart';
import 'package:mishkat_almasabih/features/mini_player/presentation/ui/mini_player_navigator_observer.dart';
import 'package:mishkat_almasabih/core/audio/app_audio_player.dart';
import 'package:mishkat_almasabih/core/audio/audio_lengths_datasource.dart';
import 'package:mishkat_almasabih/features/library/domain/usecases/get_library_books_use_case.dart';
import 'package:mishkat_almasabih/features/library/presentation/logic/library_books/library_books_cubit.dart';
import 'package:mishkat_almasabih/core/networking/ummah_api/device_timezone_datasource.dart';
import 'package:mishkat_almasabih/core/networking/ummah_api/ummah_api_cache.dart';
import 'package:mishkat_almasabih/core/networking/ummah_api/ummah_api_client.dart';
import 'package:mishkat_almasabih/core/networking/ummah_api/ummah_api_fetcher.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/data/datasources/asma_ul_husna_remote_datasource.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/data/repos/asma_ul_husna_repo_impl.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/domain/repos/asma_ul_husna_repo.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/domain/usecases/get_asma_name_use_case.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/domain/usecases/get_asma_ul_husna_use_case.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/domain/usecases/get_daily_asma_names_use_case.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/domain/usecases/get_random_asma_name_use_case.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/domain/usecases/search_asma_names_use_case.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/presentation/logic/asma_daily/asma_daily_cubit.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/presentation/logic/asma_home/asma_home_cubit.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/presentation/logic/asma_name_detail/asma_name_detail_cubit.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/presentation/logic/asma_random/asma_random_cubit.dart';
import 'package:mishkat_almasabih/features/asma_ul_husna/presentation/logic/asma_search/asma_search_cubit.dart';
import 'package:mishkat_almasabih/features/duas/data/datasources/duas_remote_datasource.dart';
import 'package:mishkat_almasabih/features/duas/data/repos/duas_repo_impl.dart';
import 'package:mishkat_almasabih/features/duas/domain/repos/duas_repo.dart';
import 'package:mishkat_almasabih/features/duas/domain/usecases/get_category_duas_use_case.dart';
import 'package:mishkat_almasabih/features/duas/domain/usecases/get_dua_categories_use_case.dart';
import 'package:mishkat_almasabih/features/duas/domain/usecases/get_dua_use_case.dart';
import 'package:mishkat_almasabih/features/duas/domain/usecases/get_duas_collection_use_case.dart';
import 'package:mishkat_almasabih/features/duas/domain/usecases/get_random_dua_use_case.dart';
import 'package:mishkat_almasabih/features/duas/domain/usecases/search_duas_use_case.dart';
import 'package:mishkat_almasabih/features/duas/presentation/logic/dua_categories/dua_categories_cubit.dart';
import 'package:mishkat_almasabih/features/duas/presentation/logic/dua_detail/dua_detail_cubit.dart';
import 'package:mishkat_almasabih/features/duas/presentation/logic/dua_list/dua_list_cubit.dart';
import 'package:mishkat_almasabih/features/duas/presentation/logic/dua_search/dua_search_cubit.dart';
import 'package:mishkat_almasabih/features/duas/presentation/logic/random_dua/random_dua_cubit.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/data/datasources/hadith_explorer_remote_datasource.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/data/repos/hadith_explorer_repo_impl.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/domain/repos/hadith_explorer_repo.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/domain/usecases/get_hadith_by_number_use_case.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/domain/usecases/get_hadith_collection_page_use_case.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/domain/usecases/get_hadith_collections_use_case.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/domain/usecases/get_random_hadith_use_case.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/domain/usecases/search_hadiths_use_case.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/presentation/logic/hadith_collection/hadith_collection_cubit.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/presentation/logic/hadith_collections/hadith_collections_cubit.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/presentation/logic/hadith_detail/hadith_detail_cubit.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/presentation/logic/hadith_search/hadith_search_cubit.dart';
import 'package:mishkat_almasabih/features/hadith_explorer/presentation/logic/random_hadith/random_hadith_cubit.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/data/datasources/islamic_calendar_remote_datasource.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/data/repos/islamic_calendar_repo_impl.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/domain/repos/islamic_calendar_repo.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/domain/usecases/convert_gregorian_to_hijri_use_case.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/domain/usecases/convert_hijri_to_gregorian_use_case.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/domain/usecases/get_hijri_year_overview_use_case.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/domain/usecases/get_islamic_events_use_case.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/domain/usecases/get_moon_use_case.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/domain/usecases/get_today_hijri_use_case.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/domain/usecases/get_upcoming_new_moons_use_case.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/presentation/logic/calendar_home/islamic_calendar_home_cubit.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/presentation/logic/date_converter/date_converter_cubit.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/presentation/logic/hijri_months/hijri_months_cubit.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/presentation/logic/islamic_events/islamic_events_cubit.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/presentation/logic/moon_phases/moon_phases_cubit.dart';
import 'package:mishkat_almasabih/features/islamic_names/data/datasources/islamic_names_remote_datasource.dart';
import 'package:mishkat_almasabih/features/islamic_names/data/repos/islamic_names_repo_impl.dart';
import 'package:mishkat_almasabih/features/islamic_names/domain/repos/islamic_names_repo.dart';
import 'package:mishkat_almasabih/features/islamic_names/domain/usecases/get_islamic_name_use_case.dart';
import 'package:mishkat_almasabih/features/islamic_names/domain/usecases/get_islamic_names_use_case.dart';
import 'package:mishkat_almasabih/features/islamic_names/domain/usecases/get_random_islamic_name_use_case.dart';
import 'package:mishkat_almasabih/features/islamic_names/domain/usecases/search_islamic_names_use_case.dart';
import 'package:mishkat_almasabih/features/islamic_names/presentation/logic/name_detail/name_detail_cubit.dart';
import 'package:mishkat_almasabih/features/islamic_names/presentation/logic/names_list/names_list_cubit.dart';
import 'package:mishkat_almasabih/features/islamic_names/presentation/logic/names_search/names_search_cubit.dart';
import 'package:mishkat_almasabih/features/islamic_names/presentation/logic/random_name/random_name_cubit.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/data/datasources/prayer_timetable_remote_datasource.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/data/datasources/timetable_location_local_datasource.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/data/datasources/timetable_settings_local_datasource.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/data/repos/prayer_timetable_repo_impl.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/domain/repos/prayer_timetable_repo.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/domain/usecases/get_daily_prayer_times_use_case.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/domain/usecases/get_monthly_timetable_use_case.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/domain/usecases/get_prayer_methods_use_case.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/domain/usecases/get_prayer_status_use_case.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/domain/usecases/get_qibla_direction_use_case.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/domain/usecases/get_ramadan_timetable_use_case.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/domain/usecases/get_timetable_context_use_case.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/domain/usecases/get_upcoming_ramadan_use_case.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/domain/usecases/timetable_settings_use_cases.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/presentation/logic/monthly_timetable/monthly_timetable_cubit.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/presentation/logic/qibla/qibla_cubit.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/presentation/logic/ramadan_timetable/ramadan_timetable_cubit.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/presentation/logic/timetable_home/prayer_timetable_home_cubit.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/presentation/logic/timetable_settings/timetable_settings_cubit.dart';
import 'package:mishkat_almasabih/features/quran_hub/data/datasources/quran_hub_preferences_local_datasource.dart';
import 'package:mishkat_almasabih/features/quran_hub/data/repos/reciter_photos_repo_impl.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/repos/reciter_photos_repo.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/usecases/reciter_photos_use_case.dart';
import 'package:mishkat_almasabih/features/quran_hub/presentation/logic/reciter_photos/reciter_photos_cubit.dart';
import 'package:mishkat_almasabih/features/quran_hub/data/datasources/quran_hub_cloud_datasource.dart';
import 'package:mishkat_almasabih/features/quran_hub/data/datasources/quran_hub_remote_datasource.dart';
import 'package:mishkat_almasabih/features/quran_hub/data/datasources/quran_listen_player_datasource.dart';
import 'package:mishkat_almasabih/features/quran_hub/data/repos/quran_hub_preferences_repo_impl.dart';
import 'package:mishkat_almasabih/features/quran_hub/data/repos/quran_hub_repo_impl.dart';
import 'package:mishkat_almasabih/features/quran_hub/data/repos/quran_listen_player_repo_impl.dart';
import 'package:mishkat_almasabih/features/quran_hub/data/repos/quran_study_repo_impl.dart';
import 'package:mishkat_almasabih/features/quran_hub/data/datasources/surah_downloads_local_datasource.dart';
import 'package:mishkat_almasabih/features/quran_hub/data/repos/surah_downloads_repo_impl.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/repos/surah_downloads_repo.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/usecases/surah_download_use_cases.dart';
import 'package:mishkat_almasabih/features/quran_hub/presentation/logic/downloads/surah_downloads_cubit.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/repos/quran_hub_repos.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/usecases/quran_hub_preferences_use_cases.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/usecases/quran_hub_use_cases.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/usecases/quran_listen_use_cases.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/usecases/quran_study_use_cases.dart';
import 'package:mishkat_almasabih/features/quran_hub/presentation/logic/catalog/quran_hub_cubits.dart';
import 'package:mishkat_almasabih/features/quran_hub/data/datasources/collection_reminder_datasource.dart';
import 'package:mishkat_almasabih/features/quran_hub/data/repos/collection_reminder_repo_impl.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/repos/collection_reminder_repo.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/usecases/collection_reminder_use_cases.dart';
import 'package:mishkat_almasabih/features/quran_hub/presentation/logic/reminders/collection_reminders_cubit.dart';
import 'package:mishkat_almasabih/features/quran_hub/presentation/logic/listen/quran_listen_cubit.dart';
import 'package:mishkat_almasabih/features/quran_hub/presentation/logic/study/ayah_study_cubit.dart';
import 'package:mishkat_almasabih/features/quran_hub/presentation/logic/study/ayah_mutashabihat_cubit.dart';
import 'package:mishkat_almasabih/features/quran_hub/presentation/logic/study/mutashabihat_cubits.dart';
import 'package:mishkat_almasabih/features/quran_hub/presentation/logic/study/surah_tafsir_reader_cubit.dart';
import 'package:mishkat_almasabih/features/ummah_api_status/data/datasources/ummah_api_status_remote_datasource.dart';
import 'package:mishkat_almasabih/features/ummah_api_status/data/repos/ummah_api_status_repo_impl.dart';
import 'package:mishkat_almasabih/features/ummah_api_status/domain/repos/ummah_api_status_repo.dart';
import 'package:mishkat_almasabih/features/ummah_api_status/domain/usecases/get_ummah_api_status_use_case.dart';
import 'package:mishkat_almasabih/features/ummah_api_status/presentation/logic/ummah_api_status_cubit.dart';
import 'package:mishkat_almasabih/features/zakat/data/datasources/zakat_local_datasource.dart';
import 'package:mishkat_almasabih/features/zakat/data/datasources/zakat_remote_datasource.dart';
import 'package:mishkat_almasabih/features/zakat/data/repos/zakat_repo_impl.dart';
import 'package:mishkat_almasabih/features/zakat/domain/repos/zakat_repo.dart';
import 'package:mishkat_almasabih/features/zakat/domain/usecases/calculate_agriculture_zakat_use_case.dart';
import 'package:mishkat_almasabih/features/zakat/domain/usecases/calculate_zakat_use_case.dart';
import 'package:mishkat_almasabih/features/zakat/domain/usecases/get_metal_prices_use_case.dart';
import 'package:mishkat_almasabih/features/zakat/domain/usecases/get_nisab_use_case.dart';
import 'package:mishkat_almasabih/features/zakat/domain/usecases/get_zakat_info_use_case.dart';
import 'package:mishkat_almasabih/features/zakat/domain/usecases/validate_zakat_input_use_case.dart';
import 'package:mishkat_almasabih/features/zakat/domain/usecases/zakat_currency_use_cases.dart';
import 'package:mishkat_almasabih/features/zakat/presentation/logic/agriculture_zakat/agriculture_zakat_cubit.dart';
import 'package:mishkat_almasabih/features/zakat/presentation/logic/zakat_calculator/zakat_calculator_cubit.dart';
import 'package:mishkat_almasabih/features/zakat/presentation/logic/zakat_guide/zakat_guide_cubit.dart';
import 'package:mishkat_almasabih/features/zakat/presentation/logic/zakat_home/zakat_home_cubit.dart';

final getIt = GetIt.instance;

Future<void> setUpGetIt() async {
  _registerCore();
  _registerSession();
  _registerAuthentication();
  _registerProfile();
  _registerLibrary();
  _registerChapters();
  _registerAhadith();
  _registerNavigation();
  _registerBookmarks();
  _registerDailyHadith();
  _registerCategories();
  _registerSearch();
  _registerRandomAhadith();
  _registerHadithAnalysis();
  _registerSerag();
  _registerPrayerTimes();
  _registerQiblah();
  _registerRamadanTasks();
  _registerOnboarding();
  _registerSuggestions();
  _registerTheme();
  _registerReadingPreferences();
  _registerReadAloud();
  _registerQuran();
  _registerDailyAyah();
  _registerQuranWird();
  _registerDashboardWidget();
  _registerAzkar();
  _registerMainNavigation();
  _registerMiniPlayer();
  _registerUmmahApi();
  _registerQuranHub();
  _registerUmmahApiStatus();
  _registerHadithExplorer();
  _registerDuas();
  _registerAsmaUlHusna();
  _registerIslamicNames();
  _registerZakat();
  _registerIslamicCalendar();
  _registerPrayerTimetable();
}

/// What background tasks need, for the isolates they run in: those never
/// run [setUpGetIt], and have no use for its network and Firebase setup.
void setUpBackgroundGetIt() {
  if (getIt.isRegistered<SyncDailyAyahUseCase>()) return;
  _registerQuranText();
  _registerDailyAyah();
  // A plain Dio: the app's own carries Firebase Performance, which this
  // isolate never initialises.
  getIt.registerLazySingleton<CustomApiService>(
    () => CustomApiService(
      Dio(
        BaseOptions(
          connectTimeout: const Duration(seconds: 30),
          receiveTimeout: const Duration(seconds: 30),
        ),
      ),
    ),
  );
  getIt.registerLazySingleton<HadeethEncDataSource>(
    () => HadeethEncDataSource(),
  );
  _registerDailyHadith();
}

void _registerCore() {
  final Dio dio = DioFactory.getDio();

  getIt.registerLazySingleton<Connectivity>(() => Connectivity());
  getIt.registerLazySingleton<NetworkInfo>(
    () => NetworkInfoImpl(getIt<Connectivity>()),
  );
  getIt.registerLazySingleton<ApiService>(() => ApiService(dio));
  getIt.registerLazySingleton<CategoryApiService>(
    () => CategoryApiService(dio),
  );
  getIt.registerLazySingleton<CustomApiService>(() => CustomApiService(dio));
  getIt.registerLazySingleton<HadeethEncDataSource>(
    () => HadeethEncDataSource(),
  );
  getIt.registerLazySingleton<TokenStorage>(() => TokenStorage());
  getIt.registerLazySingleton<GenericCacheService>(
    () => GenericCacheService.instance,
  );
  getIt.registerLazySingleton<FirebaseRemoteConfig>(
    () => FirebaseRemoteConfig.instance,
  );
  // The app's one player, which the Quran and the azkar recite on, so two
  // recitations can never overlap. Its file lengths are read with a client
  // of its own: the recitations come from third parties, which must never
  // see the app's headers or session token.
  getIt.registerLazySingleton<AppAudioPlayer>(
    () => AppAudioPlayer(
      AudioLengthsDataSource(
        Dio(
          BaseOptions(
            connectTimeout: const Duration(seconds: 20),
            receiveTimeout: const Duration(seconds: 20),
          ),
        ),
      ),
    ),
  );
}

void _registerSession() {
  getIt.registerLazySingleton<SessionRepo>(
    () => SessionRepoImpl(getIt(), getIt()),
  );
  getIt.registerLazySingleton<IsSignedInUseCase>(
    () => IsSignedInUseCase(getIt()),
  );
  getIt.registerLazySingleton<SignOutUseCase>(() => SignOutUseCase(getIt()));
  getIt.registerFactory<SessionCubit>(() => SessionCubit(getIt(), getIt()));
}

void _registerAuthentication() {
  getIt.registerLazySingleton<GoogleAuthDataSource>(
    () => GoogleAuthDataSourceImpl(),
  );
  getIt.registerLazySingleton<LoginRepo>(
    () => LoginRepoImpl(getIt(), getIt(), getIt()),
  );
  getIt.registerLazySingleton<LoginUseCase>(() => LoginUseCase(getIt()));
  getIt.registerLazySingleton<GoogleLoginUseCase>(
    () => GoogleLoginUseCase(getIt()),
  );
  getIt.registerFactory<LoginCubit>(() => LoginCubit(getIt(), getIt()));

  getIt.registerLazySingleton<SignupRepo>(() => SignupRepoImpl(getIt()));
  getIt.registerLazySingleton<SignupUseCase>(() => SignupUseCase(getIt()));
  getIt.registerFactory<SignupCubit>(() => SignupCubit(getIt()));
}

void _registerProfile() {
  getIt.registerLazySingleton<ProfileRepo>(
    () => ProfileRepoImpl(getIt(), getIt(), getIt()),
  );
  getIt.registerLazySingleton<GetCachedProfileUseCase>(
    () => GetCachedProfileUseCase(getIt()),
  );
  getIt.registerLazySingleton<GetProfileUseCase>(
    () => GetProfileUseCase(getIt()),
  );
  getIt.registerLazySingleton<GetUserStatsUseCase>(
    () => GetUserStatsUseCase(getIt()),
  );
  getIt.registerLazySingleton<UpdateProfileUseCase>(
    () => UpdateProfileUseCase(getIt()),
  );
  getIt.registerFactory<ProfileCubit>(() => ProfileCubit(getIt(), getIt()));
  getIt.registerFactory<UserStatsCubit>(() => UserStatsCubit(getIt()));
  getIt.registerFactory<EditProfileCubit>(() => EditProfileCubit(getIt()));
}

void _registerLibrary() {
  getIt.registerLazySingleton<LibraryRepo>(
    () => LibraryRepoImpl(getIt(), getIt()),
  );
  getIt.registerLazySingleton<GetCachedLibraryStatisticsUseCase>(
    () => GetCachedLibraryStatisticsUseCase(getIt()),
  );
  getIt.registerLazySingleton<GetLibraryStatisticsUseCase>(
    () => GetLibraryStatisticsUseCase(getIt()),
  );
  getIt.registerLazySingleton<GetCachedCategoryBooksUseCase>(
    () => GetCachedCategoryBooksUseCase(getIt()),
  );
  getIt.registerLazySingleton<GetCategoryBooksUseCase>(
    () => GetCategoryBooksUseCase(getIt()),
  );
  getIt.registerFactory<GetLibraryStatisticsCubit>(
    () => GetLibraryStatisticsCubit(getIt(), getIt()),
  );
  getIt.registerFactory<BookDataCubit>(() => BookDataCubit(getIt(), getIt()));
  getIt.registerLazySingleton<GetLibraryBooksUseCase>(
    () => GetLibraryBooksUseCase(getIt()),
  );
  getIt.registerFactory<LibraryBooksCubit>(() => LibraryBooksCubit(getIt()));
}

void _registerChapters() {
  getIt.registerLazySingleton<ChaptersRepo>(
    () => ChaptersRepoImpl(getIt(), getIt(), ChaptersProgressLocalDataSource()),
  );
  getIt.registerLazySingleton<GetCachedBookChaptersUseCase>(
    () => GetCachedBookChaptersUseCase(getIt()),
  );
  getIt.registerLazySingleton<GetBookChaptersUseCase>(
    () => GetBookChaptersUseCase(getIt()),
  );
  getIt.registerLazySingleton<GetLastReadChapterUseCase>(
    () => GetLastReadChapterUseCase(getIt()),
  );
  getIt.registerLazySingleton<SaveLastReadChapterUseCase>(
    () => SaveLastReadChapterUseCase(getIt()),
  );
  getIt.registerFactory<ChaptersCubit>(
    () => ChaptersCubit(getIt(), getIt(), getIt(), getIt()),
  );
}

void _registerAhadith() {
  getIt.registerLazySingleton<AhadithRepo>(
    () => AhadithRepoImpl(getIt(), getIt()),
  );
  getIt.registerLazySingleton<GetCachedChapterAhadithUseCase>(
    () => GetCachedChapterAhadithUseCase(getIt()),
  );
  getIt.registerLazySingleton<CacheChapterAhadithUseCase>(
    () => CacheChapterAhadithUseCase(getIt()),
  );
  getIt.registerLazySingleton<GetChapterAhadithPageUseCase>(
    () => GetChapterAhadithPageUseCase(getIt()),
  );
  getIt.registerLazySingleton<GetLocalAhadithUseCase>(
    () => GetLocalAhadithUseCase(getIt()),
  );
  getIt.registerLazySingleton<GetArbainAhadithUseCase>(
    () => GetArbainAhadithUseCase(getIt()),
  );
  getIt.registerFactory<AhadithsCubit>(
    () => AhadithsCubit(getIt(), getIt(), getIt(), getIt(), getIt()),
  );
}

void _registerNavigation() {
  getIt.registerLazySingleton<NavigationRepo>(
    () => NavigationRepoImpl(getIt(), getIt()),
  );
  getIt.registerLazySingleton<GetCachedHadithNavigationUseCase>(
    () => GetCachedHadithNavigationUseCase(getIt()),
  );
  getIt.registerLazySingleton<GetHadithNavigationUseCase>(
    () => GetHadithNavigationUseCase(getIt()),
  );
  getIt.registerLazySingleton<GetLocalHadithNavigationUseCase>(
    () => GetLocalHadithNavigationUseCase(getIt()),
  );
  getIt.registerFactory<NavigationCubit>(
    () => NavigationCubit(getIt(), getIt()),
  );
  getIt.registerFactory<LocalHadithNavigationCubit>(
    () => LocalHadithNavigationCubit(getIt()),
  );
  getIt.registerFactory<HadithReaderCubit>(
    () => HadithReaderCubit(getIt(), getIt(), getIt()),
  );
  // Opens a book hadith from a shared link.
  getIt.registerLazySingleton<GetBookHadithUseCase>(
    () => GetBookHadithUseCase(getIt(), getIt()),
  );
  getIt.registerFactory<BookHadithLinkCubit>(
    () => BookHadithLinkCubit(getIt()),
  );
}

void _registerBookmarks() {
  getIt.registerLazySingleton<SavedBooksRepo>(SavedBooksRepoImpl.new);
  getIt.registerLazySingleton(() => GetSavedBooksUseCase(getIt()));
  getIt.registerLazySingleton(() => SetBookSavedUseCase(getIt()));
  getIt.registerFactory(() => BookSaveCubit(getIt(), getIt()));
  getIt.registerFactory(
    () => SavedLibraryCubit(
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
    ),
  );
  getIt.registerLazySingleton<BookmarkRepo>(
    () => BookmarkRepoImpl(getIt(), getIt(), getIt()),
  );
  getIt.registerLazySingleton<GetCachedBookmarksUseCase>(
    () => GetCachedBookmarksUseCase(getIt()),
  );
  getIt.registerLazySingleton<GetBookmarksUseCase>(
    () => GetBookmarksUseCase(getIt()),
  );
  getIt.registerLazySingleton<GetCachedBookmarkCollectionsUseCase>(
    () => GetCachedBookmarkCollectionsUseCase(getIt()),
  );
  getIt.registerLazySingleton<GetBookmarkCollectionsUseCase>(
    () => GetBookmarkCollectionsUseCase(getIt()),
  );
  getIt.registerLazySingleton<AddBookmarkUseCase>(
    () => AddBookmarkUseCase(getIt()),
  );
  getIt.registerLazySingleton<DeleteBookmarkUseCase>(
    () => DeleteBookmarkUseCase(getIt()),
  );
  getIt.registerFactory<GetBookmarksCubit>(
    () => GetBookmarksCubit(getIt(), getIt(), getIt()),
  );
  getIt.registerFactory<GetCollectionsBookmarkCubit>(
    () => GetCollectionsBookmarkCubit(getIt(), getIt()),
  );
  getIt.registerFactory<AddCubitCubit>(() => AddCubitCubit(getIt()));
  getIt.registerFactory<DeleteCubitCubit>(() => DeleteCubitCubit(getIt()));
}

void _registerDailyHadith() {
  getIt.registerLazySingleton<DailyHadithLocalDataSource>(
    () => DailyHadithLocalDataSource(),
  );
  getIt.registerLazySingleton<DailyHadithRepo>(
    () => DailyHadithRepoImpl(
      getIt(),
      getIt(),
      getIt(),
      // Background isolates register no NetworkInfo; a request made offline
      // there fails as a network failure all the same.
      networkInfo: getIt.isRegistered<NetworkInfo>() ? getIt() : null,
    ),
  );
  getIt.registerLazySingleton<GetSavedDailyHadithUseCase>(
    () => GetSavedDailyHadithUseCase(getIt()),
  );
  getIt.registerLazySingleton<FetchDailyHadithUseCase>(
    () => FetchDailyHadithUseCase(getIt()),
  );
  getIt.registerLazySingleton<GetDailyHadithForDayUseCase>(
    () => GetDailyHadithForDayUseCase(getIt()),
  );
  getIt.registerLazySingleton<DailyHadithNotificationRepo>(
    () => DailyHadithNotificationRepoImpl(DailyHadithReminderDataSource()),
  );
  // A singleton, so calls from the sync and the switch run one at a time.
  getIt.registerLazySingleton<ScheduleDailyHadithRemindersUseCase>(
    () => ScheduleDailyHadithRemindersUseCase(getIt(), getIt()),
  );
  // A singleton, so app start and Home share one sync rather than racing.
  getIt.registerLazySingleton<SyncDailyHadithUseCase>(
    () => SyncDailyHadithUseCase(getIt(), getIt()),
  );
  getIt.registerFactory<DailyHadithCubit>(
    () => DailyHadithCubit(getIt(), getIt(), getIt()),
  );
  getIt.registerLazySingleton<GetDailyHadithNotificationEnabledUseCase>(
    () => GetDailyHadithNotificationEnabledUseCase(getIt()),
  );
  getIt.registerLazySingleton<SetDailyHadithNotificationEnabledUseCase>(
    () => SetDailyHadithNotificationEnabledUseCase(getIt(), getIt()),
  );
  getIt.registerFactory<DailyHadithNotificationCubit>(
    () => DailyHadithNotificationCubit(getIt(), getIt()),
  );
}

void _registerCategories() {
  getIt.registerLazySingleton<CategoriesDatasource>(
    () => CategoriesDatasourceImpl(getIt<CategoryApiService>()),
  );
  getIt.registerLazySingleton<CategoriesRepository>(
    () => CategoriesRepositoryImpl(getIt(), getIt(), getIt(), getIt()),
  );
  getIt.registerLazySingleton<GetCategoriesUseCase>(
    () => GetCategoriesUseCase(getIt()),
  );
  getIt.registerLazySingleton<GetAhadithByCategoryUseCase>(
    () => GetAhadithByCategoryUseCase(getIt()),
  );
  getIt.registerLazySingleton<GetCachedHadithDetailsUseCase>(
    () => GetCachedHadithDetailsUseCase(getIt()),
  );
  getIt.registerLazySingleton<GetHadithDetailsUseCase>(
    () => GetHadithDetailsUseCase(getIt()),
  );
  getIt.registerFactory<CategoriesCubit>(() => CategoriesCubit(getIt()));
  getIt.registerFactory<HadithByCategoryCubit>(
    () => HadithByCategoryCubit(getIt()),
  );
  getIt.registerFactory<HadithByCategoryDetailsCubit>(
    () => HadithByCategoryDetailsCubit(getIt(), getIt()),
  );
}

void _registerSearch() {
  getIt.registerLazySingleton<EnhancedSearchRepo>(
    () => EnhancedSearchRepoImpl(getIt(), getIt(), getIt()),
  );
  getIt.registerLazySingleton<GetCachedEnhancedSearchUseCase>(
    () => GetCachedEnhancedSearchUseCase(getIt()),
  );
  getIt.registerLazySingleton<EnhancedSearchUseCase>(
    () => EnhancedSearchUseCase(getIt()),
  );
  getIt.registerFactory<EnhancedSearchCubit>(
    () => EnhancedSearchCubit(getIt(), getIt()),
  );

  getIt.registerLazySingleton<SearchWithFiltersRepo>(
    () => SearchWithFiltersRepoImpl(getIt(), getIt(), getIt()),
  );
  getIt.registerLazySingleton<GetCachedFilteredSearchUseCase>(
    () => GetCachedFilteredSearchUseCase(getIt()),
  );
  getIt.registerLazySingleton<SearchWithFiltersUseCase>(
    () => SearchWithFiltersUseCase(getIt()),
  );
  getIt.registerFactory<SearchWithFiltersCubit>(
    () => SearchWithFiltersCubit(getIt(), getIt()),
  );

  getIt.registerLazySingleton<SearchHistoryRepo>(
    () => SearchHistoryRepoImpl(getIt(), getIt(), getIt()),
  );
  getIt.registerLazySingleton<GetSearchHistoryUseCase>(
    () => GetSearchHistoryUseCase(getIt()),
  );
  getIt.registerLazySingleton<AddSearchHistoryEntryUseCase>(
    () => AddSearchHistoryEntryUseCase(getIt()),
  );
  getIt.registerLazySingleton<DeleteSearchHistoryEntryUseCase>(
    () => DeleteSearchHistoryEntryUseCase(getIt()),
  );
  getIt.registerLazySingleton<ClearSearchHistoryUseCase>(
    () => ClearSearchHistoryUseCase(getIt()),
  );
  getIt.registerFactory<SearchHistoryCubit>(
    () => SearchHistoryCubit(getIt(), getIt(), getIt(), getIt(), getIt()),
  );
}

void _registerRandomAhadith() {
  getIt.registerLazySingleton<RandomAhadithRepo>(
    () => RandomAhadithRepoImpl(getIt(), getIt(), getIt()),
  );
  getIt.registerLazySingleton<GetRandomAhadithUseCase>(
    () => GetRandomAhadithUseCase(getIt()),
  );
  getIt.registerLazySingleton<GetCachedRandomAhadithUseCase>(
    () => GetCachedRandomAhadithUseCase(getIt()),
  );
  getIt.registerFactory<RandomAhadithCubit>(
    () => RandomAhadithCubit(getIt(), getIt()),
  );
}

void _registerHadithAnalysis() {
  getIt.registerLazySingleton<HadithAnalysisRepo>(
    () => HadithAnalysisRepoImpl(getIt(), getIt(), getIt()),
  );
  getIt.registerLazySingleton<AnalyzeHadithUseCase>(
    () => AnalyzeHadithUseCase(getIt()),
  );
  getIt.registerFactory<HadithAnalysisCubit>(
    () => HadithAnalysisCubit(getIt()),
  );
}

void _registerSerag() {
  getIt.registerLazySingleton<SeragRepo>(() => SeragRepoImpl(getIt(), getIt()));
  getIt.registerLazySingleton<AskSeragUseCase>(() => AskSeragUseCase(getIt()));
  getIt.registerFactory<SeragCubit>(() => SeragCubit(getIt()));

  getIt.registerLazySingleton<ChatHistoryRepo>(() => ChatHistoryRepoImpl());
  getIt.registerLazySingleton<LoadChatHistoryUseCase>(
    () => LoadChatHistoryUseCase(getIt()),
  );
  getIt.registerLazySingleton<SaveChatHistoryUseCase>(
    () => SaveChatHistoryUseCase(getIt()),
  );
  getIt.registerLazySingleton<ClearChatHistoryUseCase>(
    () => ClearChatHistoryUseCase(getIt()),
  );
  getIt.registerFactory<ChatHistoryCubit>(
    () => ChatHistoryCubit(getIt(), getIt(), getIt()),
  );

  getIt.registerLazySingleton<RemainingQuestionsRepo>(
    () => RemainingQuestionsRepoImpl(getIt(), getIt()),
  );
  getIt.registerLazySingleton<GetRemainingQuestionsUseCase>(
    () => GetRemainingQuestionsUseCase(getIt()),
  );
  getIt.registerFactory<RemainingQuestionsCubit>(
    () => RemainingQuestionsCubit(getIt()),
  );
}

void _registerPrayerTimes() {
  getIt.registerLazySingleton<PrayerTimesRepo>(
    () => PrayerTimesRepoImpl(
      PrayerLocationLocalDataSource(),
      PrayerTimesCalculator(),
      DeviceLocationDataSource(),
    ),
  );
  getIt.registerLazySingleton<GetSavedPrayerLocationUseCase>(
    () => GetSavedPrayerLocationUseCase(getIt()),
  );
  getIt.registerLazySingleton<SavePrayerLocationUseCase>(
    () => SavePrayerLocationUseCase(getIt()),
  );
  getIt.registerLazySingleton<CalculatePrayerTimesUseCase>(
    () => CalculatePrayerTimesUseCase(getIt()),
  );
  getIt.registerLazySingleton<GetNextPrayerUseCase>(
    () => GetNextPrayerUseCase(),
  );
  getIt.registerLazySingleton<GetPreviousPrayerUseCase>(
    () => GetPreviousPrayerUseCase(),
  );
  getIt.registerLazySingleton<RequestLocationAccessUseCase>(
    () => RequestLocationAccessUseCase(getIt()),
  );
  getIt.registerLazySingleton<GetDevicePositionUseCase>(
    () => GetDevicePositionUseCase(getIt()),
  );
  getIt.registerLazySingleton<RefreshPrayerHomeWidgetUseCase>(
    () => RefreshPrayerHomeWidgetUseCase(getIt()),
  );
  getIt.registerLazySingleton<PrayerNotificationsRepo>(
    () => PrayerNotificationsRepoImpl(),
  );
  getIt.registerLazySingleton<ReschedulePrayerNotificationsUseCase>(
    () => ReschedulePrayerNotificationsUseCase(getIt()),
  );
  getIt.registerLazySingleton<GetPrayerNotificationSettingsUseCase>(
    () => GetPrayerNotificationSettingsUseCase(getIt()),
  );
  getIt.registerLazySingleton<SetPrayerNotificationsEnabledUseCase>(
    () => SetPrayerNotificationsEnabledUseCase(getIt()),
  );
  getIt.registerLazySingleton<OpenBatteryOptimizationSettingsUseCase>(
    () => OpenBatteryOptimizationSettingsUseCase(getIt()),
  );
  getIt.registerFactory<PrayerNotificationsCubit>(
    () => PrayerNotificationsCubit(getIt(), getIt(), getIt(), getIt(), getIt()),
  );
  getIt.registerLazySingleton<GetPrayerPreReminderEnabledUseCase>(
    () => GetPrayerPreReminderEnabledUseCase(getIt()),
  );
  getIt.registerLazySingleton<SetPrayerPreReminderEnabledUseCase>(
    () => SetPrayerPreReminderEnabledUseCase(getIt()),
  );
  getIt.registerFactory<PrayerPreReminderCubit>(
    () => PrayerPreReminderCubit(getIt(), getIt()),
  );
  getIt.registerFactory<PrayerTimesCubit>(
    () => PrayerTimesCubit(
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
    ),
  );
}

void _registerQiblah() {
  getIt.registerLazySingleton<QiblahRepo>(() => QiblahRepoImpl());
  getIt.registerLazySingleton<CheckQiblahReadinessUseCase>(
    () => CheckQiblahReadinessUseCase(getIt()),
  );
  getIt.registerLazySingleton<DisposeQiblahCompassUseCase>(
    () => DisposeQiblahCompassUseCase(getIt()),
  );
  getIt.registerFactory<QiblahCubit>(() => QiblahCubit(getIt(), getIt()));
}

void _registerRamadanTasks() {
  getIt.registerLazySingleton<RamadanTasksLocalDataSource>(
    () => RamadanTasksLocalDataSource(),
  );
  getIt.registerLazySingleton<RamadanTasksRepository>(
    () => RamadanTasksRepositoryImpl(getIt<RamadanTasksLocalDataSource>()),
  );
  getIt.registerLazySingleton<RamadanConfigRemoteDataSource>(
    () => RamadanConfigRemoteDataSourceImpl(remoteConfig: getIt()),
  );
  getIt.registerLazySingleton<RamadanConfigRepository>(
    () => RamadanConfigRepositoryImpl(remoteDataSource: getIt()),
  );

  getIt.registerLazySingleton<GetTasks>(() => GetTasks(getIt()));
  getIt.registerLazySingleton<AddTask>(() => AddTask(getIt()));
  getIt.registerLazySingleton<DeleteTask>(() => DeleteTask(getIt()));
  getIt.registerLazySingleton<UpdateTask>(() => UpdateTask(getIt()));
  getIt.registerLazySingleton<ToggleDailyCompletion>(
    () => ToggleDailyCompletion(getIt()),
  );
  getIt.registerLazySingleton<ToggleTodayOnlyCompletion>(
    () => ToggleTodayOnlyCompletion(getIt()),
  );
  getIt.registerLazySingleton<EnsureDailyReset>(
    () => EnsureDailyReset(getIt()),
  );
  getIt.registerLazySingleton<ComputeProgress>(() => ComputeProgress());
  getIt.registerLazySingleton<GetRamadanCalendarUseCase>(
    () => GetRamadanCalendarUseCase(getIt()),
  );
  getIt.registerLazySingleton<InitializeRamadanConfigUseCase>(
    () => InitializeRamadanConfigUseCase(getIt()),
  );
  getIt.registerFactory<RamadanTasksCubit>(
    () => RamadanTasksCubit(
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
    ),
  );
}

void _registerOnboarding() {
  getIt.registerLazySingleton<OnboardingRepo>(
    () => OnboardingRepoImpl(OnboardingLocalDataSource()),
  );
  getIt.registerLazySingleton<IsFirstLaunchUseCase>(
    () => IsFirstLaunchUseCase(getIt()),
  );
  getIt.registerLazySingleton<CompleteOnboardingUseCase>(
    () => CompleteOnboardingUseCase(getIt()),
  );
  getIt.registerFactory<OnboardingCubit>(() => OnboardingCubit(getIt()));
}

void _registerTheme() {
  getIt.registerLazySingleton<ThemeRepo>(
    () => ThemeRepoImpl(ThemeLocalDataSource()),
  );
  getIt.registerLazySingleton<GetThemeModeUseCase>(
    () => GetThemeModeUseCase(getIt()),
  );
  getIt.registerLazySingleton<SaveThemeModeUseCase>(
    () => SaveThemeModeUseCase(getIt()),
  );
  getIt.registerLazySingleton<ThemeCubit>(() => ThemeCubit(getIt(), getIt()));
}

void _registerReadingPreferences() {
  getIt.registerLazySingleton<ReadingPreferencesRepo>(
    () => ReadingPreferencesRepoImpl(ReadingPreferencesLocalDataSource()),
  );
  getIt.registerLazySingleton<GetHadithFontScaleUseCase>(
    () => GetHadithFontScaleUseCase(getIt()),
  );
  getIt.registerLazySingleton<SaveHadithFontScaleUseCase>(
    () => SaveHadithFontScaleUseCase(getIt()),
  );
  getIt.registerLazySingleton<HadithFontScaleCubit>(
    () => HadithFontScaleCubit(getIt(), getIt()),
  );
}

void _registerReadAloud() {
  // flutter_tts delivers callbacks to one instance only, so the engine,
  // and the cubit that follows it, are app-wide singletons.
  getIt.registerLazySingleton<TextToSpeechDataSource>(
    () => TextToSpeechDataSource(),
  );
  getIt.registerLazySingleton<ReadAloudRepo>(
    () => ReadAloudRepoImpl(getIt(), ReadAloudSettingsLocalDataSource()),
  );
  getIt.registerLazySingleton<BuildHadithSpeechTrackUseCase>(
    () => const BuildHadithSpeechTrackUseCase(),
  );
  getIt.registerLazySingleton<GetReadAloudSettingsUseCase>(
    () => GetReadAloudSettingsUseCase(getIt()),
  );
  getIt.registerLazySingleton<SaveReadAloudSettingsUseCase>(
    () => SaveReadAloudSettingsUseCase(getIt()),
  );
  getIt.registerLazySingleton<WatchReadAloudSettingsUseCase>(
    () => WatchReadAloudSettingsUseCase(getIt()),
  );
  getIt.registerLazySingleton<WatchSpeechEventsUseCase>(
    () => WatchSpeechEventsUseCase(getIt()),
  );
  getIt.registerLazySingleton<InspectSpeechEngineUseCase>(
    () => InspectSpeechEngineUseCase(getIt()),
  );
  getIt.registerLazySingleton<PrepareSpeechUseCase>(
    () => PrepareSpeechUseCase(getIt(), getIt()),
  );
  getIt.registerLazySingleton<SpeakTextUseCase>(
    () => SpeakTextUseCase(getIt()),
  );
  getIt.registerLazySingleton<PauseSpeechUseCase>(
    () => PauseSpeechUseCase(getIt()),
  );
  getIt.registerLazySingleton<ResumeSpeechUseCase>(
    () => ResumeSpeechUseCase(getIt()),
  );
  getIt.registerLazySingleton<StopSpeechUseCase>(
    () => StopSpeechUseCase(getIt()),
  );
  getIt.registerLazySingleton<ExportHadithAudioUseCase>(
    () => ExportHadithAudioUseCase(getIt(), getIt(), getIt()),
  );
  getIt.registerLazySingleton<ReadAloudCubit>(
    () => ReadAloudCubit(
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
    ),
  );
  getIt.registerLazySingleton<ReadAloudSettingsCubit>(
    () => ReadAloudSettingsCubit(getIt(), getIt(), getIt()),
  );
}

/// The bundled mushaf text, which the daily ayah reads too.
void _registerQuranText() {
  getIt.registerLazySingleton<QuranTextLocalDataSource>(
    () => QuranTextLocalDataSource(),
  );
  getIt.registerLazySingleton<QuranRepo>(() => QuranRepoImpl(getIt()));
}

void _registerQuran() {
  _registerQuranText();
  getIt.registerLazySingleton<QuranReadingLocalDataSource>(
    () => QuranReadingLocalDataSource(),
  );
  getIt.registerLazySingleton<QuranReadingRepo>(
    () => QuranReadingRepoImpl(getIt()),
  );

  getIt.registerLazySingleton<GetSurahsUseCase>(
    () => GetSurahsUseCase(getIt()),
  );
  getIt.registerLazySingleton<FilterSurahsUseCase>(() => FilterSurahsUseCase());
  getIt.registerLazySingleton<GetJuzIndexUseCase>(
    () => GetJuzIndexUseCase(getIt()),
  );
  getIt.registerLazySingleton<GetPageInfoUseCase>(
    () => GetPageInfoUseCase(getIt()),
  );
  getIt.registerLazySingleton<GetAyahDetailsUseCase>(
    () => GetAyahDetailsUseCase(getIt()),
  );
  getIt.registerLazySingleton<GetPageTajweedCountsUseCase>(
    () => GetPageTajweedCountsUseCase(getIt()),
  );
  getIt.registerLazySingleton<GetFlowingPageUseCase>(
    () => GetFlowingPageUseCase(getIt()),
  );
  // A singleton so its search index is built once per app run.
  getIt.registerLazySingleton<SearchQuranUseCase>(
    () => SearchQuranUseCase(getIt()),
  );
  getIt.registerLazySingleton<GetLastReadUseCase>(
    () => GetLastReadUseCase(getIt()),
  );
  getIt.registerLazySingleton<SaveLastReadUseCase>(
    () => SaveLastReadUseCase(getIt()),
  );
  getIt.registerLazySingleton<GetQuranBookmarksUseCase>(
    () => GetQuranBookmarksUseCase(getIt()),
  );
  getIt.registerLazySingleton<ToggleQuranBookmarkUseCase>(
    () => ToggleQuranBookmarkUseCase(getIt()),
  );
  getIt.registerLazySingleton<RemoveQuranBookmarkUseCase>(
    () => RemoveQuranBookmarkUseCase(getIt()),
  );
  getIt.registerLazySingleton<GetMushafSettingsUseCase>(
    () => GetMushafSettingsUseCase(getIt()),
  );
  getIt.registerLazySingleton<SaveMushafSettingsUseCase>(
    () => SaveMushafSettingsUseCase(getIt()),
  );

  getIt.registerFactory<QuranIndexCubit>(
    () => QuranIndexCubit(
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
    ),
  );
  getIt.registerFactory<MushafReaderCubit>(
    () => MushafReaderCubit(
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      recordPageRead: getIt<RecordPageReadUseCase>(),
    ),
  );
  getIt.registerFactory<AyahDetailsCubit>(() => AyahDetailsCubit(getIt()));
  getIt.registerFactory<FlowingPageCubit>(() => FlowingPageCubit(getIt()));
  getIt.registerFactory<QuranSearchCubit>(() => QuranSearchCubit(getIt()));
  getIt.registerLazySingleton<QuranSearchHistoryRepo>(
    QuranSearchHistoryRepoImpl.new,
  );
  getIt.registerLazySingleton<QuranSearchHistoryUseCase>(
    () => QuranSearchHistoryUseCase(getIt()),
  );
  getIt.registerFactory<QuranSearchHistoryCubit>(
    () => QuranSearchHistoryCubit(getIt()),
  );

  _registerQuranCloud();
}

/// Quran reading, recitations, tafsir and translations from AlQuran Cloud.
void _registerQuranCloud() {
  // A client of its own: the service is a third party, which must never
  // see the app's headers or session token. The Quran recites on the app's
  // one player, shared with the azkar, so two recitations can never
  // overlap.
  getIt.registerLazySingleton<QuranCloudRemoteDataSource>(
    () => QuranCloudRemoteDataSource(
      Dio(
        BaseOptions(
          connectTimeout: const Duration(seconds: 20),
          receiveTimeout: const Duration(seconds: 45),
          headers: const {'Accept': 'application/json'},
        ),
      ),
    ),
  );
  getIt.registerLazySingleton<QuranCloudRepo>(
    () => QuranCloudRepoImpl(
      getIt<QuranCloudRemoteDataSource>(),
      QuranCloudCacheLocalDataSource(),
    ),
  );
  getIt.registerLazySingleton<QuranRecitationPlayerRepo>(
    () =>
        QuranRecitationPlayerRepoImpl(QuranRecitationPlayerDataSource(getIt())),
  );

  getIt.registerLazySingleton<GetQuranEditionsUseCase>(
    () => GetQuranEditionsUseCase(getIt()),
  );
  getIt.registerLazySingleton<LoadRecitationUseCase>(
    () => LoadRecitationUseCase(getIt(), getIt()),
  );
  getIt.registerLazySingleton<GetRecitationSettingsUseCase>(
    () => GetRecitationSettingsUseCase(getIt()),
  );
  getIt.registerLazySingleton<SaveRecitationSettingsUseCase>(
    () => SaveRecitationSettingsUseCase(getIt()),
  );
  getIt.registerLazySingleton<GetCommentarySettingsUseCase>(
    () => GetCommentarySettingsUseCase(getIt()),
  );
  getIt.registerLazySingleton<SaveCommentarySettingsUseCase>(
    () => SaveCommentarySettingsUseCase(getIt()),
  );
  getIt.registerLazySingleton<PlayRecitationUseCase>(
    () => PlayRecitationUseCase(getIt()),
  );
  getIt.registerLazySingleton<PauseRecitationUseCase>(
    () => PauseRecitationUseCase(getIt()),
  );
  getIt.registerLazySingleton<ResumeRecitationUseCase>(
    () => ResumeRecitationUseCase(getIt()),
  );
  getIt.registerLazySingleton<StandByRecitationUseCase>(
    () => StandByRecitationUseCase(getIt()),
  );
  getIt.registerLazySingleton<StopRecitationUseCase>(
    () => StopRecitationUseCase(getIt()),
  );
  getIt.registerLazySingleton<SkipToRecitationTrackUseCase>(
    () => SkipToRecitationTrackUseCase(getIt()),
  );
  getIt.registerLazySingleton<SetRecitationSpeedUseCase>(
    () => SetRecitationSpeedUseCase(getIt()),
  );
  getIt.registerLazySingleton<SeekRecitationUseCase>(
    () => SeekRecitationUseCase(getIt()),
  );
  getIt.registerLazySingleton<WatchRecitationUseCase>(
    () => WatchRecitationUseCase(getIt()),
  );
  getIt.registerLazySingleton<WatchRecitationCommandsUseCase>(
    () => WatchRecitationCommandsUseCase(getIt()),
  );
  getIt.registerLazySingleton<WatchRecitationTakenOverUseCase>(
    () => WatchRecitationTakenOverUseCase(getIt()),
  );
  getIt.registerLazySingleton<GetRecitationResumePointUseCase>(
    () => GetRecitationResumePointUseCase(getIt()),
  );
  getIt.registerLazySingleton<SaveRecitationResumePointUseCase>(
    () => SaveRecitationResumePointUseCase(getIt()),
  );
  getIt.registerLazySingleton<GetAyahCommentaryUseCase>(
    () => GetAyahCommentaryUseCase(getIt()),
  );
  getIt.registerLazySingleton<GetSurahCommentaryUseCase>(
    () => GetSurahCommentaryUseCase(getIt(), getIt()),
  );
  getIt.registerLazySingleton<SearchQuranEditionUseCase>(
    () => SearchQuranEditionUseCase(getIt(), getIt()),
  );
  getIt.registerLazySingleton<GetReflectionAyahUseCase>(
    () => GetReflectionAyahUseCase(getIt(), getIt()),
  );
  getIt.registerLazySingleton<GetHizbIndexUseCase>(
    () => GetHizbIndexUseCase(getIt(), getIt()),
  );

  // App-wide: a recitation plays on from screen to screen, on the mini
  // player, until it is stopped or the azkar replace it.
  getIt.registerLazySingleton<QuranRecitationCubit>(
    () => QuranRecitationCubit(
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
    ),
  );
  getIt.registerLazySingleton<FilterQuranEditionsUseCase>(
    FilterQuranEditionsUseCase.new,
  );
  getIt.registerFactory<QuranAudioCatalogCubit>(
    () => QuranAudioCatalogCubit(getIt(), getIt()),
  );
  getIt.registerFactory<QuranEditionsCubit>(
    () => QuranEditionsCubit(getIt(), getIt()),
  );
  getIt.registerFactory<AyahCommentaryCubit>(
    () => AyahCommentaryCubit(getIt(), getIt(), getIt()),
  );
  getIt.registerFactory<SurahTafsirCubit>(
    () => SurahTafsirCubit(getIt(), getIt(), getIt()),
  );
  getIt.registerFactory<QuranTafsirSearchCubit>(
    () => QuranTafsirSearchCubit(getIt(), getIt(), getIt()),
  );
  getIt.registerFactory<QuranHizbIndexCubit>(
    () => QuranHizbIndexCubit(getIt()),
  );
  getIt.registerFactory<QuranReflectionCubit>(
    () => QuranReflectionCubit(getIt(), getIt()),
  );
}

void _registerDailyAyah() {
  getIt.registerLazySingleton<DailyAyahRepo>(
    () => DailyAyahRepoImpl(
      DailyAyahWidgetDataSource(),
      DailyAyahReminderDataSource(),
    ),
  );
  getIt.registerLazySingleton<GetDailyAyahsUseCase>(
    () => GetDailyAyahsUseCase(getIt(), getIt()),
  );
  getIt.registerLazySingleton<SyncDailyAyahUseCase>(
    () => SyncDailyAyahUseCase(
      getIt(),
      getIt(),
      // iOS keeps only the 64 soonest notifications, shared with the prayer
      // reminders, so it is given fewer days at a time.
      daysAhead: Platform.isIOS ? 7 : SyncDailyAyahUseCase.defaultDaysAhead,
    ),
  );
  getIt.registerLazySingleton<GetDailyAyahReminderEnabledUseCase>(
    () => GetDailyAyahReminderEnabledUseCase(getIt()),
  );
  getIt.registerLazySingleton<SetDailyAyahReminderEnabledUseCase>(
    () => SetDailyAyahReminderEnabledUseCase(getIt(), getIt()),
  );
  getIt.registerFactory<DailyAyahReminderCubit>(
    () => DailyAyahReminderCubit(getIt(), getIt()),
  );
}

void _registerQuranWird() {
  getIt.registerLazySingleton<QuranWirdRepo>(
    () => QuranWirdRepoImpl(QuranWirdReminderDataSource()),
  );
  getIt.registerLazySingleton<SyncQuranWirdReminderUseCase>(
    () => SyncQuranWirdReminderUseCase(getIt()),
  );
  getIt.registerLazySingleton<GetQuranWirdReminderEnabledUseCase>(
    () => GetQuranWirdReminderEnabledUseCase(getIt()),
  );
  getIt.registerLazySingleton<SetQuranWirdReminderEnabledUseCase>(
    () => SetQuranWirdReminderEnabledUseCase(getIt(), getIt()),
  );
  getIt.registerFactory<QuranWirdReminderCubit>(
    () => QuranWirdReminderCubit(getIt(), getIt()),
  );

  // The daily wird: goals and progress kept on the device, fed by the
  // recitation player and the mushaf.
  getIt.registerLazySingleton<WirdProgressRepo>(
    () => WirdProgressRepoImpl(WirdProgressLocalDataSource()),
  );
  getIt.registerLazySingleton<QuranListeningActivityRepo>(
    () => QuranListeningActivityRepoImpl(
      QuranListeningActivityDataSource(getIt()),
    ),
  );
  getIt.registerLazySingleton(() => GetWirdGoalsUseCase(getIt()));
  getIt.registerLazySingleton(() => SaveWirdGoalsUseCase(getIt()));
  getIt.registerLazySingleton(() => GetWirdInsightsUseCase(getIt()));
  getIt.registerLazySingleton(() => RecordListeningUseCase(getIt()));
  getIt.registerLazySingleton(() => RecordPageReadUseCase(getIt()));
  getIt.registerLazySingleton(() => WatchQuranListeningUseCase(getIt()));
  getIt.registerLazySingleton(() => WatchWirdChangesUseCase(getIt()));
  // App-wide: it counts listening wherever the reader is in the app.
  getIt.registerLazySingleton<WirdProgressCubit>(
    () => WirdProgressCubit(
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
    ),
  );
}

/// The "مشكاة اليوم" home screen widget's own sections: the wird and the
/// recitation playing, kept in step while the app runs.
void _registerDashboardWidget() {
  getIt.registerLazySingleton<DashboardWidgetRepo>(
    () => DashboardWidgetRepoImpl(
      DashboardWidgetDataSource(),
      QuranNowPlayingDataSource(getIt()),
    ),
  );
  getIt.registerLazySingleton<DashboardWidgetSync>(
    () => DashboardWidgetSync(getIt(), getIt(), getIt()),
  );
}

void _registerAzkar() {
  getIt.registerLazySingleton<AzkarRepo>(
    () => AzkarRepoImpl(
      AzkarCatalogLocalDataSource(),
      AzkarPreferencesLocalDataSource(),
    ),
  );
  // A client of its own: the recitations come from a public CDN, which must
  // never see the app's headers or session token. They play on the app's
  // one player, shared with the Quran, so two recitations can never
  // overlap.
  getIt.registerLazySingleton<AzkarAudioRepo>(
    () => AzkarAudioRepoImpl(
      AzkarAudioCacheDataSource(
        Dio(
          BaseOptions(
            connectTimeout: const Duration(seconds: 20),
            receiveTimeout: const Duration(seconds: 60),
          ),
        ),
      ),
      AzkarAudioPlayerDataSource(getIt()),
      AzkarPreferencesLocalDataSource(),
    ),
  );

  getIt.registerLazySingleton<GetAzkarCatalogUseCase>(
    () => GetAzkarCatalogUseCase(getIt()),
  );
  // A singleton so its search index is built once per catalogue.
  getIt.registerLazySingleton<SearchAzkarUseCase>(SearchAzkarUseCase.new);
  getIt.registerLazySingleton<GetSuggestedAzkarUseCase>(
    GetSuggestedAzkarUseCase.new,
  );
  getIt.registerLazySingleton<GetTodayAzkarProgressUseCase>(
    () => GetTodayAzkarProgressUseCase(getIt()),
  );
  getIt.registerLazySingleton<SetZikrCountUseCase>(
    () => SetZikrCountUseCase(getIt()),
  );
  getIt.registerLazySingleton<ResetAzkarCategoryUseCase>(
    () => ResetAzkarCategoryUseCase(getIt()),
  );
  getIt.registerLazySingleton<GetFavoriteAzkarUseCase>(
    () => GetFavoriteAzkarUseCase(getIt()),
  );
  getIt.registerLazySingleton<ToggleFavoriteAzkarUseCase>(
    () => ToggleFavoriteAzkarUseCase(getIt()),
  );
  getIt.registerLazySingleton<GetAzkarSettingsUseCase>(
    () => GetAzkarSettingsUseCase(getIt()),
  );
  getIt.registerLazySingleton<SaveAzkarSettingsUseCase>(
    () => SaveAzkarSettingsUseCase(getIt()),
  );
  getIt.registerLazySingleton<PrepareAzkarAudioUseCase>(
    () => PrepareAzkarAudioUseCase(getIt()),
  );
  getIt.registerLazySingleton<PlayAzkarAudioUseCase>(
    () => PlayAzkarAudioUseCase(getIt()),
  );
  getIt.registerLazySingleton<PauseAzkarAudioUseCase>(
    () => PauseAzkarAudioUseCase(getIt()),
  );
  getIt.registerLazySingleton<ResumeAzkarAudioUseCase>(
    () => ResumeAzkarAudioUseCase(getIt()),
  );
  getIt.registerLazySingleton<StopAzkarAudioUseCase>(
    () => StopAzkarAudioUseCase(getIt()),
  );
  getIt.registerLazySingleton<WatchAzkarPlaybackUseCase>(
    () => WatchAzkarPlaybackUseCase(getIt()),
  );
  getIt.registerLazySingleton<StandByAzkarAudioUseCase>(
    () => StandByAzkarAudioUseCase(getIt()),
  );
  getIt.registerLazySingleton<WatchAzkarAudioCommandsUseCase>(
    () => WatchAzkarAudioCommandsUseCase(getIt()),
  );
  getIt.registerLazySingleton<WatchAzkarAudioTakenOverUseCase>(
    () => WatchAzkarAudioTakenOverUseCase(getIt()),
  );
  getIt.registerLazySingleton<GetLastAzkarAudioUseCase>(
    () => GetLastAzkarAudioUseCase(getIt()),
  );
  getIt.registerLazySingleton<SaveLastAzkarAudioUseCase>(
    () => SaveLastAzkarAudioUseCase(getIt()),
  );

  getIt.registerFactory<AzkarHomeCubit>(
    () => AzkarHomeCubit(
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
    ),
  );
  getIt.registerFactory<AzkarReaderCubit>(
    () => AzkarReaderCubit(
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
    ),
  );
  // App-wide: a recitation plays on from screen to screen, on the mini
  // player, until it is stopped or the Quran replaces it.
  getIt.registerLazySingleton<AzkarAudioCubit>(
    () => AzkarAudioCubit(
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
    ),
  );
}

void _registerSuggestions() {
  getIt.registerLazySingleton<SuggestionRepo>(
    () => SuggestionRepoImpl(SuggestionRemoteDataSource()),
  );
  getIt.registerLazySingleton<SendSuggestionUseCase>(
    () => SendSuggestionUseCase(getIt()),
  );
  getIt.registerFactory<SendSuggestionCubit>(
    () => SendSuggestionCubit(getIt()),
  );
}

void _registerMainNavigation() {
  getIt.registerFactory<MainNavigationCubit>(MainNavigationCubit.new);
}

/// The mini player over every screen: where it goes follows the app's
/// navigator.
void _registerMiniPlayer() {
  getIt.registerLazySingleton<MiniPlayerPlacementCubit>(
    MiniPlayerPlacementCubit.new,
  );
  getIt.registerLazySingleton<MiniPlayerNavigatorObserver>(
    () => MiniPlayerNavigatorObserver(getIt()),
  );
}

// ── UmmahAPI ───────────────────────────────────────────────────────────────
//
// The Islamic tools backed by UmmahAPI (https://ummahapi.com): Quran study,
// hadith explorer, duas, the 99 names, Islamic names, zakat, the Islamic
// calendar and the prayer timetable. See `UmmahApiEndpoints` for which
// endpoint each reads and which were already implemented elsewhere.

/// The client, cache and fetcher every UmmahAPI feature shares. The client
/// is its own Dio, with no app headers or session token: UmmahAPI is a
/// third party.
void _registerUmmahApi() {
  getIt.registerLazySingleton<UmmahApiClient>(
    () => UmmahApiClient.create(getIt<NetworkInfo>()),
  );
  getIt.registerLazySingleton<UmmahApiCache>(UmmahApiCache.new);
  getIt.registerLazySingleton<UmmahApiFetcher>(
    () => UmmahApiFetcher(getIt<UmmahApiCache>()),
  );
  getIt.registerLazySingleton<DeviceTimezoneDataSource>(
    DeviceTimezoneDataSource.new,
  );
}

void _registerQuranHub() {
  getIt.registerLazySingleton<QuranHubRemoteDataSource>(
    () => QuranHubRemoteDataSource(getIt<UmmahApiClient>()),
  );
  getIt.registerLazySingleton<QuranHubCloudDataSource>(
    () => QuranHubCloudDataSource(getIt<QuranCloudRemoteDataSource>()),
  );
  getIt.registerLazySingleton<QuranHubRepo>(
    () => QuranHubRepoImpl(getIt<QuranHubCloudDataSource>(), getIt()),
  );
  getIt.registerLazySingleton<QuranStudyRepo>(
    () => QuranStudyRepoImpl(getIt(), getIt()),
  );
  getIt.registerLazySingleton<QuranHubPreferencesRepo>(
    () => QuranHubPreferencesRepoImpl(QuranHubPreferencesLocalDataSource()),
  );
  // The hub's hold on the app's one player, shared with the mushaf's
  // recitation and the azkar, so two can never play at once.
  getIt.registerLazySingleton<QuranListenPlayerRepo>(
    () => QuranListenPlayerRepoImpl(QuranListenPlayerDataSource(getIt())),
  );
  // Surahs saved on the device to listen to offline, fetched with a client
  // of their own: the recitations come from third parties, which must never
  // see the app's headers or session token. The receive timeout is between
  // chunks, not for the whole file.
  getIt.registerLazySingleton<SurahDownloadsRepo>(
    () => SurahDownloadsRepoImpl(
      SurahDownloadsLocalDataSource(
        Dio(
          BaseOptions(
            connectTimeout: const Duration(seconds: 20),
            receiveTimeout: const Duration(seconds: 60),
          ),
        ),
      ),
    ),
  );

  getIt.registerLazySingleton<ReciterPhotosRepo>(ReciterPhotosRepoImpl.new);
  getIt.registerLazySingleton(() => GetReciterPhotosUseCase(getIt(), getIt()));
  // App-wide: the reciters' portraits are read once, when first needed, and
  // shown everywhere.
  getIt.registerLazySingleton<ReciterPhotosCubit>(
    () => ReciterPhotosCubit(getIt())..load(),
  );

  // Suggestions of a curated collection at its time, such as Al-Kahf on
  // Friday.
  getIt.registerLazySingleton<CollectionReminderRepo>(
    () => CollectionReminderRepoImpl(CollectionReminderDataSource()),
  );
  getIt.registerLazySingleton(() => SyncCollectionRemindersUseCase(getIt()));
  getIt.registerLazySingleton(
    () => GetCollectionRemindersEnabledUseCase(getIt()),
  );
  getIt.registerLazySingleton(
    () => SetCollectionRemindersEnabledUseCase(getIt(), getIt()),
  );
  getIt.registerFactory<CollectionRemindersCubit>(
    () => CollectionRemindersCubit(getIt(), getIt()),
  );

  getIt.registerLazySingleton(() => GetQuranLibraryInfoUseCase(getIt()));
  getIt.registerLazySingleton(() => GetHubSurahsUseCase(getIt()));
  getIt.registerLazySingleton(() => GetHubRecitersUseCase(getIt()));
  getIt.registerLazySingleton(() => GetFeaturedAyahUseCase(getIt(), getIt()));
  getIt.registerLazySingleton(() => GetSurahReadingUseCase(getIt()));
  getIt.registerLazySingleton(() => GetAyahDetailUseCase(getIt()));
  getIt.registerLazySingleton(() => GetJuzReadingUseCase(getIt()));
  getIt.registerLazySingleton(() => GetMushafPageWordsUseCase(getIt()));
  getIt.registerLazySingleton(() => GetSurahRecitationsUseCase(getIt()));
  getIt.registerLazySingleton(() => GetAyahRecitationsUseCase(getIt()));
  getIt.registerLazySingleton(() => GetMutashabihatOverviewUseCase(getIt()));
  getIt.registerLazySingleton(() => GetRandomMutashabihUseCase(getIt()));
  getIt.registerLazySingleton(() => GetSurahMutashabihatUseCase(getIt()));
  getIt.registerLazySingleton(() => GetAyahMutashabihatUseCase(getIt()));
  getIt.registerLazySingleton(() => GetTafsirSourcesUseCase(getIt()));
  getIt.registerLazySingleton(() => GetAyahTafsirUseCase(getIt()));
  getIt.registerLazySingleton(() => GetSurahTafsirUseCase(getIt()));
  getIt.registerLazySingleton(() => GetListenPreferencesUseCase(getIt()));
  getIt.registerLazySingleton(() => SaveListenPreferencesUseCase(getIt()));
  getIt.registerLazySingleton(() => ToggleFavoriteSurahUseCase(getIt()));
  getIt.registerLazySingleton(() => GetReadingPreferencesUseCase(getIt()));
  getIt.registerLazySingleton(() => SaveReadingPreferencesUseCase(getIt()));
  getIt.registerLazySingleton(
    () => StartListeningUseCase(getIt(), getIt(), getIt()),
  );
  getIt.registerLazySingleton(() => GetDownloadedSurahsUseCase(getIt()));
  getIt.registerLazySingleton(() => DownloadSurahUseCase(getIt(), getIt()));
  getIt.registerLazySingleton(() => CancelSurahDownloadUseCase(getIt()));
  getIt.registerLazySingleton(() => DeleteSurahDownloadUseCase(getIt()));
  // App-wide: a download goes on from screen to screen, and every screen
  // shows where it stands.
  getIt.registerLazySingleton<SurahDownloadsCubit>(
    () => SurahDownloadsCubit(getIt(), getIt(), getIt(), getIt())..load(),
  );
  getIt.registerLazySingleton(() => PlayListenTracksUseCase(getIt()));
  getIt.registerLazySingleton(() => PauseListeningUseCase(getIt()));
  getIt.registerLazySingleton(() => ResumeListeningUseCase(getIt()));
  getIt.registerLazySingleton(() => StandByListeningUseCase(getIt()));
  getIt.registerLazySingleton(() => StopListeningUseCase(getIt()));
  getIt.registerLazySingleton(() => SkipListeningToUseCase(getIt()));
  getIt.registerLazySingleton(() => SeekListeningUseCase(getIt()));
  getIt.registerLazySingleton(() => SetListeningSpeedUseCase(getIt()));
  getIt.registerLazySingleton(() => WatchListeningUseCase(getIt()));

  // App-wide: what plays goes on from screen to screen on the mini player.
  getIt.registerLazySingleton<QuranListenCubit>(
    () => QuranListenCubit(
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
      getIt(),
    ),
  );
  getIt.registerFactory(() => QuranCatalogCubit(getIt(), getIt(), getIt()));
  getIt.registerFactory(() => FeaturedAyahCubit(getIt()));
  getIt.registerFactory(() => JuzReaderCubit(getIt()));
  getIt.registerFactory(() => SurahRecitationsCubit(getIt()));
  getIt.registerFactory(
    () => AyahStudyCubit(getIt(), getIt(), getIt(), getIt()),
  );
  getIt.registerFactory(() => MutashabihatHomeCubit(getIt(), getIt()));
  getIt.registerFactory(() => SurahMutashabihatCubit(getIt()));
  getIt.registerFactoryParam<AyahMutashabihatCubit, int, int>(
    (surah, ayah) => AyahMutashabihatCubit(getIt(), surah, ayah),
  );
  getIt.registerFactory(() => SurahTafsirReaderCubit(getIt(), getIt()));
}

void _registerUmmahApiStatus() {
  getIt.registerLazySingleton<UmmahApiStatusRepo>(
    () => UmmahApiStatusRepoImpl(
      UmmahApiStatusRemoteDataSource(getIt()),
      getIt(),
    ),
  );
  getIt.registerLazySingleton(() => GetUmmahApiStatusUseCase(getIt()));
  getIt.registerFactory(() => UmmahApiStatusCubit(getIt()));
}

void _registerHadithExplorer() {
  getIt.registerLazySingleton(() => HadithExplorerRemoteDataSource(getIt()));
  getIt.registerLazySingleton<HadithExplorerRepo>(
    () => HadithExplorerRepoImpl(getIt(), getIt()),
  );
  getIt.registerLazySingleton(() => GetHadithCollectionsUseCase(getIt()));
  getIt.registerLazySingleton(() => GetRandomHadithUseCase(getIt()));
  getIt.registerLazySingleton(() => SearchHadithsUseCase(getIt()));
  getIt.registerLazySingleton(() => GetHadithCollectionPageUseCase(getIt()));
  getIt.registerLazySingleton(() => GetHadithByNumberUseCase(getIt()));
  getIt.registerFactory(() => HadithCollectionsCubit(getIt()));
  getIt.registerFactory(() => RandomHadithCubit(getIt()));
  getIt.registerFactory(() => HadithCollectionCubit(getIt()));
  getIt.registerFactory(() => HadithDetailCubit(getIt()));
  getIt.registerFactory(() => HadithSearchCubit(getIt()));
}

void _registerDuas() {
  getIt.registerLazySingleton(() => DuasRemoteDataSource(getIt()));
  getIt.registerLazySingleton<DuasRepo>(() => DuasRepoImpl(getIt(), getIt()));
  getIt.registerLazySingleton(() => GetDuaCategoriesUseCase(getIt()));
  getIt.registerLazySingleton(() => GetDuasCollectionUseCase(getIt()));
  getIt.registerLazySingleton(() => SearchDuasUseCase(getIt()));
  getIt.registerLazySingleton(() => GetRandomDuaUseCase(getIt()));
  getIt.registerLazySingleton(() => GetCategoryDuasUseCase(getIt()));
  getIt.registerLazySingleton(() => GetDuaUseCase(getIt()));
  getIt.registerFactory(() => DuaCategoriesCubit(getIt()));
  getIt.registerFactory(() => RandomDuaCubit(getIt()));
  getIt.registerFactory(() => DuaListCubit(getIt(), getIt()));
  getIt.registerFactory(() => DuaDetailCubit(getIt(), getIt()));
  getIt.registerFactory(() => DuaSearchCubit(getIt()));
}

void _registerAsmaUlHusna() {
  getIt.registerLazySingleton(() => AsmaUlHusnaRemoteDataSource(getIt()));
  getIt.registerLazySingleton<AsmaUlHusnaRepo>(
    () => AsmaUlHusnaRepoImpl(getIt(), getIt()),
  );
  getIt.registerLazySingleton(() => GetAsmaUlHusnaUseCase(getIt()));
  getIt.registerLazySingleton(() => GetAsmaNameUseCase(getIt()));
  getIt.registerLazySingleton(() => GetRandomAsmaNameUseCase(getIt()));
  getIt.registerLazySingleton(() => SearchAsmaNamesUseCase(getIt()));
  getIt.registerLazySingleton(() => GetDailyAsmaNamesUseCase(getIt()));
  getIt.registerFactory(() => AsmaHomeCubit(getIt()));
  getIt.registerFactory(() => AsmaRandomCubit(getIt()));
  getIt.registerFactory(() => AsmaDailyCubit(getIt()));
  getIt.registerFactory(() => AsmaSearchCubit(getIt()));
  getIt.registerFactory(() => AsmaNameDetailCubit(getIt()));
}

void _registerIslamicNames() {
  getIt.registerLazySingleton(() => IslamicNamesRemoteDataSource(getIt()));
  getIt.registerLazySingleton<IslamicNamesRepo>(
    () => IslamicNamesRepoImpl(getIt(), getIt()),
  );
  getIt.registerLazySingleton(() => GetIslamicNamesUseCase(getIt()));
  getIt.registerLazySingleton(() => SearchIslamicNamesUseCase(getIt()));
  getIt.registerLazySingleton(() => GetRandomIslamicNameUseCase(getIt()));
  getIt.registerLazySingleton(() => GetIslamicNameUseCase(getIt()));
  getIt.registerFactory(() => NamesListCubit(getIt()));
  getIt.registerFactory(() => RandomNameCubit(getIt()));
  getIt.registerFactory(() => NamesSearchCubit(getIt()));
  getIt.registerFactory(() => NameDetailCubit(getIt()));
}

void _registerZakat() {
  getIt.registerLazySingleton(() => ZakatRemoteDataSource(getIt()));
  getIt.registerLazySingleton(() => ZakatLocalDataSource());
  getIt.registerLazySingleton<ZakatRepo>(
    () => ZakatRepoImpl(getIt(), getIt(), getIt()),
  );
  getIt.registerLazySingleton(() => GetZakatInfoUseCase(getIt()));
  getIt.registerLazySingleton(() => GetMetalPricesUseCase(getIt()));
  getIt.registerLazySingleton(() => GetNisabUseCase(getIt()));
  getIt.registerLazySingleton(() => CalculateZakatUseCase(getIt()));
  getIt.registerLazySingleton(() => CalculateAgricultureZakatUseCase(getIt()));
  getIt.registerLazySingleton(() => const ValidateZakatInputUseCase());
  getIt.registerLazySingleton(() => GetPreferredCurrencyUseCase(getIt()));
  getIt.registerLazySingleton(() => SavePreferredCurrencyUseCase(getIt()));
  getIt.registerFactory(
    () => ZakatHomeCubit(getIt(), getIt(), getIt(), getIt()),
  );
  getIt.registerFactory(() => ZakatCalculatorCubit(getIt(), getIt(), getIt()));
  getIt.registerFactory(() => AgricultureZakatCubit(getIt(), getIt()));
  getIt.registerFactory(() => ZakatGuideCubit(getIt()));
}

void _registerIslamicCalendar() {
  getIt.registerLazySingleton(() => IslamicCalendarRemoteDataSource(getIt()));
  getIt.registerLazySingleton<IslamicCalendarRepo>(
    () => IslamicCalendarRepoImpl(getIt(), getIt(), getIt()),
  );
  getIt.registerLazySingleton(() => GetTodayHijriUseCase(getIt()));
  getIt.registerLazySingleton(() => ConvertGregorianToHijriUseCase(getIt()));
  getIt.registerLazySingleton(() => ConvertHijriToGregorianUseCase(getIt()));
  getIt.registerLazySingleton(() => GetHijriYearOverviewUseCase(getIt()));
  getIt.registerLazySingleton(() => GetIslamicEventsUseCase(getIt()));
  getIt.registerLazySingleton(() => GetMoonUseCase(getIt()));
  getIt.registerLazySingleton(() => GetUpcomingNewMoonsUseCase(getIt()));
  getIt.registerFactory(
    () => IslamicCalendarHomeCubit(getIt(), getIt(), getIt()),
  );
  getIt.registerFactory(() => DateConverterCubit(getIt(), getIt()));
  getIt.registerFactory(() => HijriMonthsCubit(getIt(), getIt()));
  getIt.registerFactory(() => IslamicEventsCubit(getIt()));
  getIt.registerFactory(() => MoonPhasesCubit(getIt(), getIt()));
}

void _registerPrayerTimetable() {
  getIt.registerLazySingleton(() => PrayerTimetableRemoteDataSource(getIt()));
  getIt.registerLazySingleton<PrayerTimetableRepo>(
    () => PrayerTimetableRepoImpl(
      getIt(),
      getIt(),
      TimetableLocationLocalDataSource(),
      TimetableSettingsLocalDataSource(),
      getIt(),
    ),
  );
  getIt.registerLazySingleton(() => GetTimetableContextUseCase(getIt()));
  getIt.registerLazySingleton(() => GetTimetableSettingsUseCase(getIt()));
  getIt.registerLazySingleton(() => SaveTimetableSettingsUseCase(getIt()));
  getIt.registerLazySingleton(() => GetPrayerMethodsUseCase(getIt()));
  getIt.registerLazySingleton(() => GetDailyPrayerTimesUseCase(getIt()));
  getIt.registerLazySingleton(() => GetMonthlyTimetableUseCase(getIt()));
  getIt.registerLazySingleton(() => GetUpcomingRamadanUseCase(getIt()));
  getIt.registerLazySingleton(() => GetRamadanTimetableUseCase(getIt()));
  getIt.registerLazySingleton(() => GetQiblaDirectionUseCase(getIt()));
  getIt.registerLazySingleton(() => const GetPrayerStatusUseCase());
  getIt.registerFactory(
    () => PrayerTimetableHomeCubit(getIt(), getIt(), getIt()),
  );
  getIt.registerFactory(() => QiblaCubit(getIt(), getIt()));
  getIt.registerFactory(() => MonthlyTimetableCubit(getIt(), getIt()));
  getIt.registerFactory(() => RamadanTimetableCubit(getIt(), getIt(), getIt()));
  getIt.registerFactory(
    () => TimetableSettingsCubit(getIt(), getIt(), getIt()),
  );
}

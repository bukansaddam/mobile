import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:akar/core/di/service_locator.dart';
import 'package:akar/core/offline/offline_master_cache_local_datasource.dart';
import 'package:akar/core/offline/offline_queue_local_datasource.dart';
import 'package:akar/core/offline/offline_sync_coordinator.dart';
import 'package:akar/core/security/secure_token_storage.dart';
import 'package:akar/core/services/app_update_service.dart';
import 'package:akar/core/services/audio_alarm_service.dart';
import 'package:akar/core/services/audio_recorder_service.dart';
import 'package:akar/core/services/disaster_alert_service.dart';
import 'package:akar/core/services/firebase_notification_service.dart';
import 'package:akar/core/services/google_speech_service.dart';
import 'package:akar/core/theme/bloc/theme_bloc.dart';
import 'package:akar/utils/app_logger.dart';

// AI Chat
import 'package:akar/features/ai_chat/data/datasources/ai_chat_remote_datasource.dart';
import 'package:akar/features/ai_chat/data/repositories/ai_chat_repository_impl.dart';
import 'package:akar/features/ai_chat/domain/repositories/ai_chat_repository.dart';
import 'package:akar/features/ai_chat/domain/usecases/ai_chat_usecases.dart';
import 'package:akar/features/ai_chat/presentation/bloc/ai_chat_bloc.dart';

// Auth
import 'package:akar/features/auth/data/datasources/auth_local_datasource.dart';
import 'package:akar/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:akar/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:akar/features/auth/domain/repositories/auth_repository.dart';
import 'package:akar/features/auth/domain/usecases/get_saved_token_usecase.dart';
import 'package:akar/features/auth/domain/usecases/get_saved_user_usecase.dart';
import 'package:akar/features/auth/domain/usecases/login_usecase.dart';
import 'package:akar/features/auth/domain/usecases/logout_usecase.dart';
import 'package:akar/features/auth/domain/usecases/refresh_token_usecase.dart';
import 'package:akar/features/auth/domain/usecases/register_usecase.dart';
import 'package:akar/features/auth/domain/usecases/scan_ktp_usecase.dart';
import 'package:akar/features/auth/domain/usecases/send_register_otp_usecase.dart';
import 'package:akar/features/auth/presentation/bloc/auth_bloc/auth_bloc.dart';

// Profile
import 'package:akar/features/profile/data/datasources/profile_remote_datasource.dart';
import 'package:akar/features/profile/data/repositories/profile_repository_impl.dart';
import 'package:akar/features/profile/domain/repositories/profile_repository.dart';
import 'package:akar/features/profile/domain/usecases/get_profile_usecase.dart';
import 'package:akar/features/profile/domain/usecases/update_profile_usecase.dart';
import 'package:akar/features/profile/presentation/bloc/profile_bloc/profile_bloc.dart';

// Permissions
import 'package:akar/features/permissions/data/services/app_permission_service.dart';
import 'package:akar/features/permissions/domain/services/permission_gateway.dart';
import 'package:akar/features/permissions/presentation/bloc/permission_onboarding_bloc/permission_onboarding_bloc.dart';

// Vouchers
import 'package:akar/features/vouchers/data/datasources/voucher_remote_datasource.dart';
import 'package:akar/features/vouchers/data/repositories/voucher_repository_impl.dart';
import 'package:akar/features/vouchers/domain/repositories/voucher_repository.dart';
import 'package:akar/features/vouchers/domain/usecases/get_my_vouchers_usecase.dart';
import 'package:akar/features/vouchers/domain/usecases/redeem_voucher_usecase.dart';
import 'package:akar/features/vouchers/presentation/bloc/redeem_voucher_bloc/redeem_voucher_bloc.dart';
import 'package:akar/features/vouchers/presentation/bloc/voucher_list_bloc/voucher_list_bloc.dart';

// Notifications
import 'package:akar/features/notifications/data/datasources/notification_remote_datasource.dart';
import 'package:akar/features/notifications/data/repositories/notification_repository_impl.dart';
import 'package:akar/features/notifications/domain/repositories/notification_repository.dart';
import 'package:akar/features/notifications/domain/usecases/get_notification_count_usecase.dart';
import 'package:akar/features/notifications/domain/usecases/get_notifications_usecase.dart';
import 'package:akar/features/notifications/domain/usecases/mark_all_notifications_read_usecase.dart';
import 'package:akar/features/notifications/domain/usecases/mark_notification_read_usecase.dart';
import 'package:akar/features/notifications/presentation/bloc/notification_bloc/notification_bloc.dart';

// Survey
import 'package:akar/features/survey/data/datasources/survey_local_datasource.dart';
import 'package:akar/features/survey/data/datasources/survey_remote_datasource.dart';
import 'package:akar/features/survey/data/repositories/survey_repository_impl.dart';
import 'package:akar/features/survey/domain/repositories/survey_repository.dart';
import 'package:akar/features/survey/domain/usecases/get_active_monthly_survey_usecase.dart';
import 'package:akar/features/survey/domain/usecases/get_initial_quiz_usecase.dart';
import 'package:akar/features/survey/domain/usecases/get_monthly_survey_status_usecase.dart';
import 'package:akar/features/survey/domain/usecases/get_survey_history_usecase.dart';
import 'package:akar/features/survey/domain/usecases/submit_api_survey_answers_usecase.dart';
import 'package:akar/features/survey/domain/usecases/submit_initial_quiz_usecase.dart';
import 'package:akar/features/survey/domain/usecases/submit_monthly_survey_usecase.dart';
import 'package:akar/features/survey/presentation/bloc/survey_bloc/survey_bloc.dart';

// Linmas Features
import 'package:akar/features/linmas/activation/data/datasources/activation_pending_report_local_datasource.dart';
import 'package:akar/features/linmas/activation/data/datasources/activation_remote_datasource.dart';
import 'package:akar/features/linmas/activation/data/repositories/activation_repository_impl.dart';
import 'package:akar/features/linmas/activation/data/sync/activation_sync_handler.dart';
import 'package:akar/features/linmas/activation/domain/repositories/activation_repository.dart';
import 'package:akar/features/linmas/activation/domain/usecases/delete_activation_report_usecase.dart';
import 'package:akar/features/linmas/activation/domain/usecases/get_activation_runs_usecase.dart';
import 'package:akar/features/linmas/activation/domain/usecases/get_activation_submissions_usecase.dart';
import 'package:akar/features/linmas/activation/domain/usecases/submit_activation_report_usecase.dart';
import 'package:akar/features/linmas/activation/domain/usecases/update_activation_report_usecase.dart';
import 'package:akar/features/linmas/activation/presentation/bloc/activation_bloc/activation_bloc.dart';
import 'package:akar/features/linmas/analisis/presentation/bloc/analisis_bloc/analisis_bloc.dart';
import 'package:akar/features/linmas/announcement/data/datasources/announcement_remote_datasource.dart';
import 'package:akar/features/linmas/announcement/data/repositories/announcement_repository_impl.dart';
import 'package:akar/features/linmas/announcement/domain/repositories/announcement_repository.dart';
import 'package:akar/features/linmas/announcement/domain/usecases/get_announcements_usecase.dart';
import 'package:akar/features/linmas/announcement/presentation/bloc/announcement_bloc.dart';
import 'package:akar/features/linmas/bank_sampah/data/datasources/bank_sampah_remote_datasource.dart';
import 'package:akar/features/linmas/bank_sampah/data/repositories/bank_sampah_repository_impl.dart';
import 'package:akar/features/linmas/bank_sampah/data/sync/bank_sampah_sync_handler.dart';
import 'package:akar/features/linmas/bank_sampah/domain/repositories/bank_sampah_repository.dart';
import 'package:akar/features/linmas/bank_sampah/domain/usecases/add_bank_sampah_location_usecase.dart';
import 'package:akar/features/linmas/bank_sampah/domain/usecases/add_bank_sampah_report_usecase.dart';
import 'package:akar/features/linmas/bank_sampah/domain/usecases/delete_bank_sampah_report_usecase.dart';
import 'package:akar/features/linmas/bank_sampah/domain/usecases/get_bank_sampah_locations_usecase.dart';
import 'package:akar/features/linmas/bank_sampah/domain/usecases/get_bank_sampah_reports_usecase.dart';
import 'package:akar/features/linmas/bank_sampah/domain/usecases/update_bank_sampah_report_usecase.dart';
import 'package:akar/features/linmas/bank_sampah/presentation/bloc/bank_sampah_bloc/bank_sampah_bloc.dart';
import 'package:akar/features/linmas/dashboard/data/datasources/member_dashboard_remote_datasource.dart';
import 'package:akar/features/linmas/dashboard/data/repositories/member_dashboard_repository_impl.dart';
import 'package:akar/features/linmas/dashboard/domain/repositories/member_dashboard_repository.dart';
import 'package:akar/features/linmas/dashboard/domain/usecases/get_member_dashboard_usecase.dart';
import 'package:akar/features/linmas/dashboard/presentation/bloc/member_dashboard_bloc.dart';
import 'package:akar/features/linmas/data_update/data/datasources/data_update_remote_datasource.dart';
import 'package:akar/features/linmas/data_update/data/repositories/data_update_repository_impl.dart';
import 'package:akar/features/linmas/data_update/domain/repositories/data_update_repository.dart';
import 'package:akar/features/linmas/data_update/domain/usecases/get_data_update_profile_usecase.dart';
import 'package:akar/features/linmas/data_update/domain/usecases/submit_data_update_usecase.dart';
import 'package:akar/features/linmas/data_update/presentation/bloc/data_update_bloc/data_update_bloc.dart';
import 'package:akar/features/linmas/demografi/institusi/data/datasources/institusi_remote_datasource.dart';
import 'package:akar/features/linmas/demografi/institusi/data/repositories/institusi_repository_impl.dart';
import 'package:akar/features/linmas/demografi/institusi/domain/repositories/institusi_repository.dart';
import 'package:akar/features/linmas/demografi/institusi/domain/usecases/add_institusi_usecase.dart';
import 'package:akar/features/linmas/demografi/institusi/domain/usecases/delete_institusi_usecase.dart';
import 'package:akar/features/linmas/demografi/institusi/domain/usecases/get_institusi_categories_usecase.dart';
import 'package:akar/features/linmas/demografi/institusi/domain/usecases/get_institusi_list_usecase.dart';
import 'package:akar/features/linmas/demografi/institusi/domain/usecases/update_institusi_usecase.dart';
import 'package:akar/features/linmas/demografi/institusi/presentation/bloc/institusi_bloc/institusi_bloc.dart';
import 'package:akar/features/linmas/demografi/organisasi/data/datasources/organisasi_remote_datasource.dart';
import 'package:akar/features/linmas/demografi/organisasi/data/repositories/organisasi_repository_impl.dart';
import 'package:akar/features/linmas/demografi/organisasi/domain/repositories/organisasi_repository.dart';
import 'package:akar/features/linmas/demografi/organisasi/domain/usecases/add_organisasi_usecase.dart';
import 'package:akar/features/linmas/demografi/organisasi/domain/usecases/delete_organisasi_usecase.dart';
import 'package:akar/features/linmas/demografi/organisasi/domain/usecases/get_organisasi_list_usecase.dart';
import 'package:akar/features/linmas/demografi/organisasi/domain/usecases/update_organisasi_usecase.dart';
import 'package:akar/features/linmas/demografi/organisasi/presentation/bloc/organisasi_bloc/organisasi_bloc.dart';
import 'package:akar/features/linmas/demografi/tokoh/data/datasources/tokoh_remote_datasource.dart';
import 'package:akar/features/linmas/demografi/tokoh/data/repositories/tokoh_repository_impl.dart';
import 'package:akar/features/linmas/demografi/tokoh/domain/repositories/tokoh_repository.dart';
import 'package:akar/features/linmas/demografi/tokoh/domain/usecases/add_tokoh_usecase.dart';
import 'package:akar/features/linmas/demografi/tokoh/domain/usecases/delete_tokoh_usecase.dart';
import 'package:akar/features/linmas/demografi/tokoh/domain/usecases/get_tokoh_list_usecase.dart';
import 'package:akar/features/linmas/demografi/tokoh/domain/usecases/update_tokoh_usecase.dart';
import 'package:akar/features/linmas/demografi/tokoh/presentation/bloc/tokoh_bloc/tokoh_bloc.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/data/datasources/pip_remote_datasource.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/data/repositories/pip_assistance_repository_impl.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/data/repositories/pip_complaint_repository_impl.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/repositories/pip_assistance_repository.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/repositories/pip_complaint_repository.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/usecases/create_pip_complaint_usecase.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/usecases/get_pip_assistance_record_usecase.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/usecases/get_pip_complaint_detail_usecase.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/usecases/get_pip_complaints_usecase.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/domain/usecases/submit_pip_student_profile_usecase.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/presentation/bloc/pip_assistance_bloc/pip_assistance_bloc.dart';
import 'package:akar/features/linmas/jaga_indonesia_pintar/presentation/bloc/pip_complaint_bloc/pip_complaint_bloc.dart';
import 'package:akar/features/linmas/jaga_tanah/data/datasources/jaga_tanah_remote_datasource.dart';
import 'package:akar/features/linmas/jaga_tanah/data/repositories/jaga_tanah_repository_impl.dart';
import 'package:akar/features/linmas/jaga_tanah/data/sync/jaga_tanah_sync_handler.dart';
import 'package:akar/features/linmas/jaga_tanah/domain/repositories/jaga_tanah_repository.dart';
import 'package:akar/features/linmas/jaga_tanah/domain/usecases/create_jaga_tanah_report_usecase.dart';
import 'package:akar/features/linmas/jaga_tanah/domain/usecases/delete_jaga_tanah_report_usecase.dart';
import 'package:akar/features/linmas/jaga_tanah/domain/usecases/get_jaga_tanah_categories_usecase.dart';
import 'package:akar/features/linmas/jaga_tanah/domain/usecases/get_jaga_tanah_detail_usecase.dart';
import 'package:akar/features/linmas/jaga_tanah/domain/usecases/get_jaga_tanah_regions_usecase.dart';
import 'package:akar/features/linmas/jaga_tanah/domain/usecases/get_my_jaga_tanah_reports_usecase.dart';
import 'package:akar/features/linmas/jaga_tanah/domain/usecases/update_jaga_tanah_report_usecase.dart';
import 'package:akar/features/linmas/jaga_tanah/presentation/bloc/create_jaga_tanah_bloc/create_jaga_tanah_bloc.dart';
import 'package:akar/features/linmas/jaga_tanah/presentation/bloc/jaga_tanah_detail_bloc/jaga_tanah_detail_bloc.dart';
import 'package:akar/features/linmas/jaga_tanah/presentation/bloc/jaga_tanah_list_bloc/jaga_tanah_list_bloc.dart';
import 'package:akar/features/bansos/data/datasources/bansos_mock_datasource.dart';
import 'package:akar/features/bansos/data/datasources/bansos_remote_datasource.dart';
import 'package:akar/features/bansos/data/repositories/bansos_repository_impl.dart';
import 'package:akar/features/bansos/data/sync/bansos_sync_handler.dart';
import 'package:akar/features/bansos/domain/repositories/bansos_repository.dart';
import 'package:akar/features/bansos/domain/usecases/bansos_usecases.dart';
import 'package:akar/features/bansos/presentation/bloc/bansos_bloc/bansos_bloc.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/data/datasources/jaga_budidaya_ikan_demo_datasource.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/data/datasources/jaga_budidaya_ikan_remote_datasource.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/data/repositories/jaga_budidaya_ikan_repository_impl.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/data/sync/jaga_budidaya_ikan_sync_handler.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/domain/repositories/jaga_budidaya_ikan_repository.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/domain/usecases/create_budidaya_ikan_report_usecase.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/domain/usecases/delete_budidaya_ikan_report_usecase.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/domain/usecases/get_budidaya_ikan_report_detail_usecase.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/domain/usecases/get_budidaya_ikan_sites_usecase.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/domain/usecases/get_my_budidaya_ikan_reports_usecase.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/domain/usecases/update_budidaya_ikan_report_usecase.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/presentation/bloc/jaga_budidaya_ikan_detail_bloc/jaga_budidaya_ikan_detail_bloc.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/presentation/bloc/jaga_budidaya_ikan_form_bloc/jaga_budidaya_ikan_form_bloc.dart';
import 'package:akar/features/linmas/jaga_budidaya_ikan/presentation/bloc/jaga_budidaya_ikan_list_bloc/jaga_budidaya_ikan_list_bloc.dart';
import 'package:akar/features/linmas/jaga_incinerator/data/datasources/jaga_incinerator_demo_datasource.dart';
import 'package:akar/features/linmas/jaga_incinerator/data/datasources/jaga_incinerator_remote_datasource.dart';
import 'package:akar/features/linmas/jaga_incinerator/data/repositories/jaga_incinerator_repository_impl.dart';
import 'package:akar/features/linmas/jaga_incinerator/data/sync/jaga_incinerator_sync_handler.dart';
import 'package:akar/features/linmas/jaga_incinerator/domain/repositories/jaga_incinerator_repository.dart';
import 'package:akar/features/linmas/jaga_incinerator/domain/usecases/create_incinerator_report_usecase.dart';
import 'package:akar/features/linmas/jaga_incinerator/domain/usecases/delete_incinerator_report_usecase.dart';
import 'package:akar/features/linmas/jaga_incinerator/domain/usecases/get_incinerator_report_detail_usecase.dart';
import 'package:akar/features/linmas/jaga_incinerator/domain/usecases/get_incinerator_units_usecase.dart';
import 'package:akar/features/linmas/jaga_incinerator/domain/usecases/get_my_incinerator_reports_usecase.dart';
import 'package:akar/features/linmas/jaga_incinerator/domain/usecases/update_incinerator_report_usecase.dart';
import 'package:akar/features/linmas/jaga_incinerator/presentation/bloc/jaga_incinerator_detail_bloc/jaga_incinerator_detail_bloc.dart';
import 'package:akar/features/linmas/jaga_incinerator/presentation/bloc/jaga_incinerator_form_bloc/jaga_incinerator_form_bloc.dart';
import 'package:akar/features/linmas/jaga_incinerator/presentation/bloc/jaga_incinerator_list_bloc/jaga_incinerator_list_bloc.dart';
import 'package:akar/features/linmas/mijel/data/datasources/mijel_demo_datasource.dart';
import 'package:akar/features/linmas/mijel/data/datasources/mijel_remote_datasource.dart';
import 'package:akar/features/linmas/mijel/data/repositories/mijel_repository_impl.dart';
import 'package:akar/features/linmas/mijel/data/sync/mijel_sync_handler.dart';
import 'package:akar/features/linmas/mijel/domain/repositories/mijel_repository.dart';
import 'package:akar/features/linmas/mijel/domain/usecases/create_mijel_deposit_usecase.dart';
import 'package:akar/features/linmas/mijel/domain/usecases/delete_mijel_deposit_usecase.dart';
import 'package:akar/features/linmas/mijel/domain/usecases/get_mijel_deposits_usecase.dart';
import 'package:akar/features/linmas/mijel/domain/usecases/get_mijel_locations_usecase.dart';
import 'package:akar/features/linmas/mijel/domain/usecases/update_mijel_deposit_usecase.dart';
import 'package:akar/features/linmas/mijel/presentation/bloc/mijel_bloc/mijel_bloc.dart';
import 'package:akar/features/linmas/panic/data/datasources/panic_remote_datasource.dart';
import 'package:akar/features/linmas/panic/data/repositories/panic_repository_impl.dart';
import 'package:akar/features/linmas/panic/domain/repositories/panic_repository.dart';
import 'package:akar/features/linmas/panic/domain/usecases/get_nearby_members_usecase.dart';
import 'package:akar/features/linmas/panic/domain/usecases/send_panic_alert_usecase.dart';
import 'package:akar/features/linmas/panic/presentation/bloc/panic_bloc/panic_bloc.dart';
import 'package:akar/features/linmas/presensi/data/datasources/presensi_remote_datasource.dart';
import 'package:akar/features/linmas/presensi/data/repositories/presensi_repository_impl.dart';
import 'package:akar/features/linmas/presensi/domain/repositories/presensi_repository.dart';
import 'package:akar/features/linmas/presensi/domain/usecases/submit_presensi_usecase.dart';
import 'package:akar/features/linmas/presensi/presentation/bloc/presensi_bloc/presensi_bloc.dart';
import 'package:akar/features/linmas/ronda_malam/data/datasources/ronda_remote_datasource.dart';
import 'package:akar/features/linmas/ronda_malam/data/repositories/ronda_repository_impl.dart';
import 'package:akar/features/linmas/ronda_malam/data/sync/ronda_sync_handler.dart';
import 'package:akar/features/linmas/ronda_malam/domain/repositories/ronda_repository.dart';
import 'package:akar/features/linmas/ronda_malam/domain/usecases/submit_ronda_laporan_usecase.dart';
import 'package:akar/features/linmas/ronda_malam/presentation/bloc/ronda_bloc/ronda_bloc.dart';
import 'package:akar/features/linmas/tracking/data/datasources/tracking_remote_datasource.dart';
import 'package:akar/features/linmas/tracking/data/repositories/tracking_repository_impl.dart';
import 'package:akar/features/linmas/tracking/domain/repositories/tracking_repository.dart';
import 'package:akar/features/linmas/tracking/domain/usecases/send_location_usecase.dart';
import 'package:akar/features/linmas/tracking/presentation/bloc/tracking_bloc/tracking_bloc.dart';

// Masyarakat Features
import 'package:akar/features/masyarakat/complaint/data/datasources/complaint_remote_datasource.dart';
import 'package:akar/features/masyarakat/complaint/data/datasources/location_native_datasource.dart';
import 'package:akar/features/masyarakat/complaint/data/datasources/location_remote_datasource.dart';
import 'package:akar/features/masyarakat/complaint/data/repositories/complaint_repository_impl.dart';
import 'package:akar/features/masyarakat/complaint/data/repositories/location_repository_impl.dart';
import 'package:akar/features/masyarakat/complaint/data/sync/complaint_sync_handler.dart';
import 'package:akar/features/masyarakat/complaint/domain/repositories/complaint_repository.dart';
import 'package:akar/features/masyarakat/complaint/domain/repositories/location_repository.dart';
import 'package:akar/features/masyarakat/complaint/domain/usecases/create_complaint_usecase.dart';
import 'package:akar/features/masyarakat/complaint/domain/usecases/delete_complaint_usecase.dart';
import 'package:akar/features/masyarakat/complaint/domain/usecases/get_address_from_latlng_usecase.dart';
import 'package:akar/features/masyarakat/complaint/domain/usecases/get_complaint_detail_usecase.dart';
import 'package:akar/features/masyarakat/complaint/domain/usecases/get_current_location_usecase.dart';
import 'package:akar/features/masyarakat/complaint/domain/usecases/get_incident_categories_usecase.dart';
import 'package:akar/features/masyarakat/complaint/domain/usecases/get_location_suggestions_usecase.dart';
import 'package:akar/features/masyarakat/complaint/domain/usecases/get_my_complaints_usecase.dart';
import 'package:akar/features/masyarakat/complaint/domain/usecases/get_public_complaints_usecase.dart';
import 'package:akar/features/masyarakat/complaint/domain/usecases/search_coordinates_usecase.dart';
import 'package:akar/features/masyarakat/complaint/domain/usecases/update_complaint_usecase.dart';
import 'package:akar/features/masyarakat/complaint/presentation/bloc/complaint_detail_bloc/complaint_detail_bloc.dart';
import 'package:akar/features/masyarakat/complaint/presentation/bloc/complaint_list_bloc/complaint_list_bloc.dart';
import 'package:akar/features/masyarakat/complaint/presentation/bloc/create_complaint_bloc/create_complaint_bloc.dart';
import 'package:akar/features/masyarakat/complaint/presentation/bloc/location_picker_bloc/location_picker_bloc.dart';
import 'package:akar/features/masyarakat/complaint/presentation/bloc/my_complaint_list_bloc/my_complaint_list_bloc.dart';
import 'package:akar/features/masyarakat/linmas_application/data/datasources/linmas_application_remote_datasource.dart';
import 'package:akar/features/masyarakat/linmas_application/data/datasources/linmas_offer_local_datasource.dart';
import 'package:akar/features/masyarakat/linmas_application/data/repositories/linmas_application_repository_impl.dart';
import 'package:akar/features/masyarakat/linmas_application/domain/repositories/linmas_application_repository.dart';
import 'package:akar/features/masyarakat/linmas_application/domain/usecases/activate_linmas_role_usecase.dart';
import 'package:akar/features/masyarakat/linmas_application/domain/usecases/get_my_linmas_application_usecase.dart';
import 'package:akar/features/masyarakat/linmas_application/domain/usecases/submit_linmas_application_usecase.dart';
import 'package:akar/features/masyarakat/linmas_application/presentation/bloc/linmas_application_bloc/linmas_application_bloc.dart';
import 'package:akar/features/masyarakat/main/presentation/bloc/main_bloc/main_bloc.dart';

// Web Demo Implementations
import 'package:akar/web_demo/datasources/web_demo_ai_speech_datasources.dart';
import 'package:akar/web_demo/datasources/web_demo_auth_profile_datasources.dart';
import 'package:akar/web_demo/datasources/web_demo_demografi_datasources.dart';
import 'package:akar/web_demo/datasources/web_demo_jaga_datasources.dart';
import 'package:akar/web_demo/datasources/web_demo_linmas_ops_datasources.dart';
import 'package:akar/web_demo/datasources/web_demo_masyarakat_datasources.dart';
import 'package:akar/web_demo/services/web_demo_notification_service.dart';
import 'package:akar/web_demo/services/web_demo_permission_gateway.dart';
import 'package:akar/web_demo/services/web_demo_secure_token_storage.dart';
import 'package:akar/web_demo/store/web_demo_session_store.dart';

/// Shared GetIt locator exposed for Web Demo callers and tests.
GetIt get webDemoSl => sl;

/// Initializes all dependencies for the isolated Web Demo runtime.
///
/// Uses in-memory WebDemo datasources, no-op notification/permission gateways,
/// and in-memory offline queues so no Firebase, native plugins, or network calls
/// are ever invoked.
Future<void> initWebDemoDependencies({
  WebDemoRole initialRole = WebDemoRole.masyarakat,
  bool startAuthenticated = true,
}) async {
  await sl.reset(dispose: true);

  final store = WebDemoSessionStore.instance;
  store.reset();
  store.switchRole(initialRole);

  // Core & External (Isolated)
  final sharedPreferences = await SharedPreferences.getInstance();
  sl.registerLazySingleton<SharedPreferences>(() => sharedPreferences);
  sl.registerLazySingleton<SecureTokenStorage>(
    () => WebDemoSecureTokenStorage(),
  );
  sl.registerLazySingleton<ThemeBloc>(
    () => ThemeBloc(sharedPreferences: sl<SharedPreferences>()),
  );
  sl.registerLazySingleton<Dio>(() => Dio());
  sl.registerLazySingleton<GoogleSpeechService>(
    () => WebDemoGoogleSpeechService(),
  );
  sl.registerLazySingleton<AppUpdateService>(
    () => AppUpdateService(dio: sl<Dio>(), prefs: sl<SharedPreferences>()),
  );
  sl.registerLazySingleton<AudioRecorderService>(() => AudioRecorderService());
  sl.registerLazySingleton<AudioAlarmService>(() => AudioAlarmService());
  sl.registerLazySingleton<DisasterAlertService>(
    () => DisasterAlertService(sl<AudioAlarmService>()),
  );
  sl.registerLazySingleton<FirebaseNotificationService>(
    () => WebDemoNotificationService(
      prefs: sl<SharedPreferences>(),
      dio: sl<Dio>(),
      disasterAlertService: sl<DisasterAlertService>(),
    ),
  );
  sl.registerLazySingleton<PermissionGateway>(
    () => WebDemoPermissionGateway(),
  );
  sl.registerLazySingleton<AppPermissionService>(
    () => AppPermissionService(gateway: sl<PermissionGateway>()),
  );

  // Offline Engine (In-Memory)
  sl.registerLazySingleton<OfflineQueueLocalDatasource>(
    () => OfflineQueueLocalDatasource(useInMemory: true),
  );
  sl.registerLazySingleton<OfflineMasterCacheLocalDatasource>(
    () => OfflineMasterCacheLocalDatasource(dio: sl<Dio>(), useInMemory: true),
  );
  sl.registerLazySingleton<OfflineSyncCoordinator>(() {
    final coordinator = OfflineSyncCoordinator(
      queueDatasource: sl(),
      currentUserIdResolver: () {
        if (sl.isRegistered<AuthLocalDatasource>()) {
          return sl<AuthLocalDatasource>().getCachedUserId() ?? '';
        }
        return '';
      },
      notificationService: sl<FirebaseNotificationService>(),
    );
    coordinator
      ..registerHandler(RondaSyncHandler(remoteDatasource: sl()))
      ..registerHandler(JagaTanahSyncHandler(remoteDatasource: sl()))
      ..registerHandler(ComplaintSyncHandler(remoteDatasource: sl()))
      ..registerHandler(BankSampahSyncHandler(remoteDataSource: sl()))
      ..registerHandler(MijelSyncHandler(remoteDataSource: sl()))
      ..registerHandler(ActivationSyncHandler(remoteDatasource: sl()))
      ..registerHandler(BansosSyncHandler(remoteDatasource: sl()))
      ..registerHandler(JagaIncineratorSyncHandler(remoteDataSource: sl()))
      ..registerHandler(JagaBudidayaIkanSyncHandler(remoteDataSource: sl()));
    return coordinator;
  });

  // Data Sources (100% WebDemo / In-Memory)
  sl.registerLazySingleton<AuthLocalDatasource>(
    () => AuthLocalDatasourceImpl(
      sharedPreferences: sl(),
      tokenStorage: sl<SecureTokenStorage>(),
    ),
  );
  sl.registerLazySingleton<AuthRemoteDatasource>(
    () => WebDemoAuthRemoteDatasource(store: store),
  );
  sl.registerLazySingleton<ProfileRemoteDatasource>(
    () => WebDemoProfileRemoteDatasource(store: store),
  );
  sl.registerLazySingleton<TrackingRemoteDatasource>(
    () => WebDemoTrackingRemoteDatasource(store: store),
  );
  sl.registerLazySingleton<PanicRemoteDatasource>(
    () => WebDemoPanicRemoteDatasource(store: store),
  );
  sl.registerLazySingleton<PresensiRemoteDatasource>(
    () => WebDemoPresensiRemoteDatasource(store: store),
  );
  sl.registerLazySingleton<RondaRemoteDatasource>(
    () => WebDemoRondaRemoteDatasource(store: store),
  );
  sl.registerLazySingleton<TokohRemoteDatasource>(
    () => WebDemoTokohRemoteDatasource(store: store),
  );
  sl.registerLazySingleton<OrganisasiRemoteDatasource>(
    () => WebDemoOrganisasiRemoteDatasource(store: store),
  );
  sl.registerLazySingleton<InstitusiRemoteDatasource>(
    () => WebDemoInstitusiRemoteDatasource(store: store),
  );
  sl.registerLazySingleton<AnnouncementRemoteDatasource>(
    () => WebDemoAnnouncementRemoteDatasource(),
  );
  sl.registerLazySingleton<BankSampahRemoteDataSource>(
    () => WebDemoBankSampahRemoteDataSource(store: store),
  );
  sl.registerLazySingleton<MijelRemoteDataSource>(
    () => MijelDemoDataSourceImpl(),
  );
  sl.registerLazySingleton<BansosRemoteDatasource>(
    () => BansosMockDatasource(),
  );
  sl.registerLazySingleton<JagaIncineratorRemoteDataSource>(
    () => JagaIncineratorDemoDataSourceImpl(),
  );
  sl.registerLazySingleton<JagaBudidayaIkanRemoteDataSource>(
    () => JagaBudidayaIkanDemoDataSourceImpl(),
  );
  sl.registerLazySingleton<MemberDashboardRemoteDataSource>(
    () => WebDemoMemberDashboardRemoteDataSource(store: store),
  );
  sl.registerLazySingleton<LocationRemoteDataSource>(
    () => WebDemoLocationRemoteDataSource(),
  );
  sl.registerLazySingleton<LocationNativeDataSource>(
    () => WebDemoLocationNativeDataSource(),
  );
  sl.registerLazySingleton<ComplaintRemoteDatasource>(
    () => WebDemoComplaintRemoteDatasource(),
  );
  sl.registerLazySingleton<JagaTanahRemoteDatasource>(
    () => WebDemoJagaTanahRemoteDatasource(store: store),
  );
  sl.registerLazySingleton<PipRemoteDatasource>(
    () => WebDemoPipRemoteDatasource(store: store),
  );
  sl.registerLazySingleton<NotificationRemoteDatasource>(
    () => WebDemoNotificationRemoteDatasource(),
  );
  sl.registerLazySingleton<ActivationRemoteDatasource>(
    () => WebDemoActivationRemoteDatasource(store: store),
  );
  sl.registerLazySingleton<ActivationPendingReportLocalDatasource>(
    () => ActivationPendingReportLocalDatasource(),
  );
  sl.registerLazySingleton<SurveyLocalDatasource>(
    () => SurveyLocalDatasourceImpl(sharedPreferences: sl()),
  );
  sl.registerLazySingleton<SurveyRemoteDatasource>(
    () => WebDemoSurveyRemoteDatasource(),
  );
  sl.registerLazySingleton<VoucherRemoteDatasource>(
    () => WebDemoVoucherRemoteDatasource(),
  );
  sl.registerLazySingleton<AiChatRemoteDatasource>(
    () => WebDemoAiChatRemoteDatasource(store: store),
  );
  sl.registerLazySingleton<LinmasOfferLocalDatasource>(
    () => LinmasOfferLocalDatasourceImpl(sl<SharedPreferences>()),
  );
  sl.registerLazySingleton<LinmasApplicationRemoteDatasource>(
    () => WebDemoLinmasApplicationRemoteDatasource(),
  );
  sl.registerLazySingleton<DataUpdateRemoteDatasource>(
    () => WebDemoDataUpdateRemoteDatasource(store: store),
  );

  // Repositories
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      remoteDatasource: sl(),
      localDatasource: sl(),
      surveyLocalDatasource: sl(),
    ),
  );
  sl.registerLazySingleton<ProfileRepository>(
    () => ProfileRepositoryImpl(
      remoteDatasource: sl(),
      localDatasource: sl(),
      surveyLocalDatasource: sl(),
    ),
  );
  sl.registerLazySingleton<TrackingRepository>(
    () => TrackingRepositoryImpl(remoteDatasource: sl()),
  );
  sl.registerLazySingleton<PanicRepository>(
    () => PanicRepositoryImpl(remoteDatasource: sl()),
  );
  sl.registerLazySingleton<PresensiRepository>(
    () => PresensiRepositoryImpl(remoteDatasource: sl()),
  );
  sl.registerLazySingleton<RondaRepository>(
    () => RondaRepositoryImpl(remoteDatasource: sl()),
  );
  sl.registerLazySingleton<TokohRepository>(
    () => TokohRepositoryImpl(remoteDatasource: sl()),
  );
  sl.registerLazySingleton<OrganisasiRepository>(
    () => OrganisasiRepositoryImpl(remoteDatasource: sl()),
  );
  sl.registerLazySingleton<InstitusiRepository>(
    () => InstitusiRepositoryImpl(remoteDatasource: sl()),
  );
  sl.registerLazySingleton<AnnouncementRepository>(
    () => AnnouncementRepositoryImpl(remoteDatasource: sl()),
  );
  sl.registerLazySingleton<BankSampahRepository>(
    () => BankSampahRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<MijelRepository>(
    () => MijelRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<BansosRepository>(
    () => BansosRepositoryImpl(
      remoteDatasource: sl<BansosRemoteDatasource>(),
      cacheDatasource: sl<OfflineMasterCacheLocalDatasource>(),
    ),
  );
  sl.registerLazySingleton<JagaIncineratorRepository>(
    () => JagaIncineratorRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<JagaBudidayaIkanRepository>(
    () => JagaBudidayaIkanRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<MemberDashboardRepository>(
    () => MemberDashboardRepositoryImpl(remoteDataSource: sl()),
  );
  sl.registerLazySingleton<LocationRepository>(
    () => LocationRepositoryImpl(
      remoteDataSource: sl<LocationRemoteDataSource>(),
      nativeDataSource: sl<LocationNativeDataSource>(),
    ),
  );
  sl.registerLazySingleton<ComplaintRepository>(
    () => ComplaintRepositoryImpl(remoteDatasource: sl()),
  );
  sl.registerLazySingleton<JagaTanahRepository>(
    () => JagaTanahRepositoryImpl(remoteDatasource: sl()),
  );
  sl.registerLazySingleton<PipAssistanceRepository>(
    () => PipAssistanceRepositoryImpl(remoteDatasource: sl()),
  );
  sl.registerLazySingleton<PipComplaintRepository>(
    () => PipComplaintRepositoryImpl(remoteDatasource: sl()),
  );
  sl.registerLazySingleton<NotificationRepository>(
    () => NotificationRepositoryImpl(remoteDatasource: sl()),
  );
  sl.registerLazySingleton<ActivationRepository>(
    () => ActivationRepositoryImpl(remoteDatasource: sl()),
  );
  sl.registerLazySingleton<SurveyRepository>(
    () => SurveyRepositoryImpl(localDatasource: sl(), remoteDatasource: sl()),
  );
  sl.registerLazySingleton<VoucherRepository>(
    () => VoucherRepositoryImpl(remoteDatasource: sl()),
  );
  sl.registerLazySingleton<AiChatRepository>(
    () => AiChatRepositoryImpl(sl<AiChatRemoteDatasource>()),
  );
  sl.registerLazySingleton<LinmasApplicationRepository>(
    () => LinmasApplicationRepositoryImpl(
      remoteDatasource: sl<LinmasApplicationRemoteDatasource>(),
      authLocalDatasource: sl<AuthLocalDatasource>(),
      surveyLocalDatasource: sl<SurveyLocalDatasource>(),
    ),
  );
  sl.registerLazySingleton<DataUpdateRepository>(
    () => DataUpdateRepositoryImpl(
      remoteDatasource: sl<DataUpdateRemoteDatasource>(),
      authLocalDatasource: sl<AuthLocalDatasource>(),
    ),
  );

  // Use Cases
  sl.registerLazySingleton<LoginUsecase>(() => LoginUsecase(sl()));
  sl.registerLazySingleton<RegisterUsecase>(() => RegisterUsecase(sl()));
  sl.registerLazySingleton<ScanKtpUsecase>(() => ScanKtpUsecase(sl()));
  sl.registerLazySingleton<SendRegisterOtpUsecase>(
    () => SendRegisterOtpUsecase(sl()),
  );
  sl.registerLazySingleton<GetSavedUserUsecase>(
    () => GetSavedUserUsecase(sl()),
  );
  sl.registerLazySingleton<GetSavedTokenUsecase>(
    () => GetSavedTokenUsecase(sl()),
  );
  sl.registerLazySingleton<GetProfileUsecase>(() => GetProfileUsecase(sl()));
  sl.registerLazySingleton<UpdateProfileUsecase>(
    () => UpdateProfileUsecase(sl()),
  );
  sl.registerLazySingleton<LogoutUsecase>(() => LogoutUsecase(sl()));
  sl.registerLazySingleton<RefreshTokenUsecase>(
    () => RefreshTokenUsecase(sl()),
  );
  sl.registerLazySingleton<SendLocationUsecase>(
    () => SendLocationUsecase(sl()),
  );
  sl.registerLazySingleton<GetNearbyMembersUsecase>(
    () => GetNearbyMembersUsecase(sl()),
  );
  sl.registerLazySingleton<SendPanicAlertUsecase>(
    () => SendPanicAlertUsecase(sl()),
  );
  sl.registerLazySingleton<SubmitPresensiUsecase>(
    () => SubmitPresensiUsecase(sl()),
  );
  sl.registerLazySingleton<SubmitRondaLaporanUsecase>(
    () => SubmitRondaLaporanUsecase(sl()),
  );
  sl.registerLazySingleton<GetTokohListUsecase>(
    () => GetTokohListUsecase(sl()),
  );
  sl.registerLazySingleton<AddTokohUsecase>(() => AddTokohUsecase(sl()));
  sl.registerLazySingleton<UpdateTokohUsecase>(() => UpdateTokohUsecase(sl()));
  sl.registerLazySingleton<DeleteTokohUsecase>(() => DeleteTokohUsecase(sl()));
  sl.registerLazySingleton<GetOrganisasiListUsecase>(
    () => GetOrganisasiListUsecase(sl()),
  );
  sl.registerLazySingleton<AddOrganisasiUsecase>(
    () => AddOrganisasiUsecase(sl()),
  );
  sl.registerLazySingleton<UpdateOrganisasiUsecase>(
    () => UpdateOrganisasiUsecase(sl()),
  );
  sl.registerLazySingleton<DeleteOrganisasiUsecase>(
    () => DeleteOrganisasiUsecase(sl()),
  );
  sl.registerLazySingleton<GetInstitusiListUsecase>(
    () => GetInstitusiListUsecase(sl()),
  );
  sl.registerLazySingleton<GetInstitusiCategoriesUsecase>(
    () => GetInstitusiCategoriesUsecase(sl()),
  );
  sl.registerLazySingleton<AddInstitusiUsecase>(
    () => AddInstitusiUsecase(sl()),
  );
  sl.registerLazySingleton<UpdateInstitusiUsecase>(
    () => UpdateInstitusiUsecase(sl()),
  );
  sl.registerLazySingleton<DeleteInstitusiUsecase>(
    () => DeleteInstitusiUsecase(sl()),
  );
  sl.registerLazySingleton<GetBankSampahReportsUsecase>(
    () => GetBankSampahReportsUsecase(sl()),
  );
  sl.registerLazySingleton<AddBankSampahReportUsecase>(
    () => AddBankSampahReportUsecase(sl()),
  );
  sl.registerLazySingleton<UpdateBankSampahReportUsecase>(
    () => UpdateBankSampahReportUsecase(sl()),
  );
  sl.registerLazySingleton<DeleteBankSampahReportUsecase>(
    () => DeleteBankSampahReportUsecase(sl()),
  );
  sl.registerLazySingleton<GetBankSampahLocationsUsecase>(
    () => GetBankSampahLocationsUsecase(sl()),
  );
  sl.registerLazySingleton<AddBankSampahLocationUsecase>(
    () => AddBankSampahLocationUsecase(sl()),
  );
  sl.registerLazySingleton<GetMijelDepositsUseCase>(
    () => GetMijelDepositsUseCase(sl()),
  );
  sl.registerLazySingleton<GetMijelLocationsUseCase>(
    () => GetMijelLocationsUseCase(sl()),
  );
  sl.registerLazySingleton<CreateMijelDepositUseCase>(
    () => CreateMijelDepositUseCase(sl()),
  );
  sl.registerLazySingleton<UpdateMijelDepositUseCase>(
    () => UpdateMijelDepositUseCase(sl()),
  );
  sl.registerLazySingleton<DeleteMijelDepositUseCase>(
    () => DeleteMijelDepositUseCase(sl()),
  );
  sl.registerLazySingleton<GetBansosProgramsUsecase>(
    () => GetBansosProgramsUsecase(sl<BansosRepository>()),
  );
  sl.registerLazySingleton<GetBansosProgramDetailUsecase>(
    () => GetBansosProgramDetailUsecase(sl<BansosRepository>()),
  );
  sl.registerLazySingleton<SearchBansosGiversUsecase>(
    () => SearchBansosGiversUsecase(sl<BansosRepository>()),
  );
  sl.registerLazySingleton<SubmitBansosReceiptUsecase>(
    () => SubmitBansosReceiptUsecase(sl<BansosRepository>()),
  );
  sl.registerLazySingleton<UpdateBansosReceiptUsecase>(
    () => UpdateBansosReceiptUsecase(sl<BansosRepository>()),
  );
  sl.registerLazySingleton<DeleteBansosReceiptUsecase>(
    () => DeleteBansosReceiptUsecase(sl<BansosRepository>()),
  );
  sl.registerLazySingleton<GetIncineratorUnitsUseCase>(
    () => GetIncineratorUnitsUseCase(sl()),
  );
  sl.registerLazySingleton<GetMyIncineratorReportsUseCase>(
    () => GetMyIncineratorReportsUseCase(sl()),
  );
  sl.registerLazySingleton<GetIncineratorReportDetailUseCase>(
    () => GetIncineratorReportDetailUseCase(sl()),
  );
  sl.registerLazySingleton<CreateIncineratorReportUseCase>(
    () => CreateIncineratorReportUseCase(sl()),
  );
  sl.registerLazySingleton<UpdateIncineratorReportUseCase>(
    () => UpdateIncineratorReportUseCase(sl()),
  );
  sl.registerLazySingleton<DeleteIncineratorReportUseCase>(
    () => DeleteIncineratorReportUseCase(sl()),
  );
  sl.registerLazySingleton<GetBudidayaIkanSitesUseCase>(
    () => GetBudidayaIkanSitesUseCase(sl()),
  );
  sl.registerLazySingleton<GetMyBudidayaIkanReportsUseCase>(
    () => GetMyBudidayaIkanReportsUseCase(sl()),
  );
  sl.registerLazySingleton<GetBudidayaIkanReportDetailUseCase>(
    () => GetBudidayaIkanReportDetailUseCase(sl()),
  );
  sl.registerLazySingleton<CreateBudidayaIkanReportUseCase>(
    () => CreateBudidayaIkanReportUseCase(sl()),
  );
  sl.registerLazySingleton<UpdateBudidayaIkanReportUseCase>(
    () => UpdateBudidayaIkanReportUseCase(sl()),
  );
  sl.registerLazySingleton<DeleteBudidayaIkanReportUseCase>(
    () => DeleteBudidayaIkanReportUseCase(sl()),
  );
  sl.registerLazySingleton<GetMemberDashboardUsecase>(
    () => GetMemberDashboardUsecase(sl()),
  );
  sl.registerLazySingleton<GetAnnouncementsUsecase>(
    () => GetAnnouncementsUsecase(sl()),
  );
  sl.registerLazySingleton(
    () => GetLocationSuggestionsUseCase(sl<LocationRepository>()),
  );
  sl.registerLazySingleton(
    () => GetAddressFromLatLngUseCase(sl<LocationRepository>()),
  );
  sl.registerLazySingleton(
    () => SearchCoordinatesUseCase(sl<LocationRepository>()),
  );
  sl.registerLazySingleton(
    () => GetCurrentLocationUseCase(sl<LocationRepository>()),
  );
  sl.registerLazySingleton<CreateComplaintUsecase>(
    () => CreateComplaintUsecase(sl()),
  );
  sl.registerLazySingleton<UpdateComplaintUsecase>(
    () => UpdateComplaintUsecase(sl()),
  );
  sl.registerLazySingleton<DeleteComplaintUsecase>(
    () => DeleteComplaintUsecase(sl()),
  );
  sl.registerLazySingleton<GetMyComplaintsUsecase>(
    () => GetMyComplaintsUsecase(sl()),
  );
  sl.registerLazySingleton<GetIncidentCategoriesUsecase>(
    () => GetIncidentCategoriesUsecase(sl()),
  );
  sl.registerLazySingleton<GetComplaintDetailUsecase>(
    () => GetComplaintDetailUsecase(sl()),
  );
  sl.registerLazySingleton<GetPublicComplaintsUsecase>(
    () => GetPublicComplaintsUsecase(sl()),
  );
  sl.registerLazySingleton<GetMyJagaTanahReportsUsecase>(
    () => GetMyJagaTanahReportsUsecase(sl()),
  );
  sl.registerLazySingleton<GetJagaTanahCategoriesUsecase>(
    () => GetJagaTanahCategoriesUsecase(sl()),
  );
  sl.registerLazySingleton<CreateJagaTanahReportUsecase>(
    () => CreateJagaTanahReportUsecase(sl()),
  );
  sl.registerLazySingleton<UpdateJagaTanahReportUsecase>(
    () => UpdateJagaTanahReportUsecase(sl()),
  );
  sl.registerLazySingleton<DeleteJagaTanahReportUsecase>(
    () => DeleteJagaTanahReportUsecase(sl()),
  );
  sl.registerLazySingleton<GetJagaTanahDetailUsecase>(
    () => GetJagaTanahDetailUsecase(sl()),
  );
  sl.registerLazySingleton<GetJagaTanahRegionsUsecase>(
    () => GetJagaTanahRegionsUsecase(sl()),
  );
  sl.registerLazySingleton<GetPipAssistanceRecordUsecase>(
    () => GetPipAssistanceRecordUsecase(sl()),
  );
  sl.registerLazySingleton<SubmitPipStudentProfileUsecase>(
    () => SubmitPipStudentProfileUsecase(sl()),
  );
  sl.registerLazySingleton<GetPipComplaintsUsecase>(
    () => GetPipComplaintsUsecase(sl()),
  );
  sl.registerLazySingleton<GetPipComplaintDetailUsecase>(
    () => GetPipComplaintDetailUsecase(sl()),
  );
  sl.registerLazySingleton<CreatePipComplaintUsecase>(
    () => CreatePipComplaintUsecase(sl()),
  );
  sl.registerLazySingleton<GetNotificationsUsecase>(
    () => GetNotificationsUsecase(sl()),
  );
  sl.registerLazySingleton<GetNotificationCountUsecase>(
    () => GetNotificationCountUsecase(sl()),
  );
  sl.registerLazySingleton<MarkNotificationReadUsecase>(
    () => MarkNotificationReadUsecase(sl()),
  );
  sl.registerLazySingleton<MarkAllNotificationsReadUsecase>(
    () => MarkAllNotificationsReadUsecase(sl()),
  );
  sl.registerLazySingleton<GetActivationRunsUsecase>(
    () => GetActivationRunsUsecase(sl()),
  );
  sl.registerLazySingleton<GetActivationSubmissionsUsecase>(
    () => GetActivationSubmissionsUsecase(sl()),
  );
  sl.registerLazySingleton<SubmitActivationReportUsecase>(
    () => SubmitActivationReportUsecase(sl()),
  );
  sl.registerLazySingleton<UpdateActivationReportUsecase>(
    () => UpdateActivationReportUsecase(sl()),
  );
  sl.registerLazySingleton<DeleteActivationReportUsecase>(
    () => DeleteActivationReportUsecase(sl()),
  );
  sl.registerLazySingleton<GetMonthlySurveyStatusUsecase>(
    () => GetMonthlySurveyStatusUsecase(sl()),
  );
  sl.registerLazySingleton<GetActiveMonthlySurveyUsecase>(
    () => GetActiveMonthlySurveyUsecase(sl()),
  );
  sl.registerLazySingleton<SubmitMonthlySurveyUsecase>(
    () => SubmitMonthlySurveyUsecase(sl()),
  );
  sl.registerLazySingleton<SubmitApiSurveyAnswersUsecase>(
    () => SubmitApiSurveyAnswersUsecase(sl()),
  );
  sl.registerLazySingleton<GetInitialQuizUsecase>(
    () => GetInitialQuizUsecase(sl()),
  );
  sl.registerLazySingleton<SubmitInitialQuizUsecase>(
    () => SubmitInitialQuizUsecase(sl()),
  );
  sl.registerLazySingleton<GetSurveyHistoryUsecase>(
    () => GetSurveyHistoryUsecase(sl()),
  );
  sl.registerLazySingleton<GetMyVouchersUsecase>(
    () => GetMyVouchersUsecase(sl()),
  );
  sl.registerLazySingleton<RedeemVoucherUsecase>(
    () => RedeemVoucherUsecase(sl()),
  );
  sl.registerLazySingleton<GetAiChatStatusUsecase>(
    () => GetAiChatStatusUsecase(sl<AiChatRepository>()),
  );
  sl.registerLazySingleton<SendAiChatMessageUsecase>(
    () => SendAiChatMessageUsecase(sl<AiChatRepository>()),
  );
  sl.registerLazySingleton<GetAiChatSessionsUsecase>(
    () => GetAiChatSessionsUsecase(sl<AiChatRepository>()),
  );
  sl.registerLazySingleton<CreateAiChatSessionUsecase>(
    () => CreateAiChatSessionUsecase(sl<AiChatRepository>()),
  );
  sl.registerLazySingleton<GetAiChatSessionDetailUsecase>(
    () => GetAiChatSessionDetailUsecase(sl<AiChatRepository>()),
  );
  sl.registerLazySingleton<RenameAiChatSessionUsecase>(
    () => RenameAiChatSessionUsecase(sl<AiChatRepository>()),
  );
  sl.registerLazySingleton<DeleteAiChatSessionUsecase>(
    () => DeleteAiChatSessionUsecase(sl<AiChatRepository>()),
  );
  sl.registerLazySingleton<GetMyLinmasApplicationUsecase>(
    () => GetMyLinmasApplicationUsecase(sl<LinmasApplicationRepository>()),
  );
  sl.registerLazySingleton<SubmitLinmasApplicationUsecase>(
    () => SubmitLinmasApplicationUsecase(sl<LinmasApplicationRepository>()),
  );
  sl.registerLazySingleton<ActivateLinmasRoleUsecase>(
    () => ActivateLinmasRoleUsecase(sl<LinmasApplicationRepository>()),
  );
  sl.registerLazySingleton<GetDataUpdateProfileUsecase>(
    () => GetDataUpdateProfileUsecase(sl<DataUpdateRepository>()),
  );
  sl.registerLazySingleton<SubmitDataUpdateUsecase>(
    () => SubmitDataUpdateUsecase(sl<DataUpdateRepository>()),
  );

  // BLoCs
  sl.registerLazySingleton<AuthBloc>(
    () => AuthBloc(
      loginUsecase: sl(),
      registerUsecase: sl(),
      getSavedUserUsecase: sl(),
      getSavedTokenUsecase: sl(),
      logoutUsecase: sl(),
      refreshTokenUsecase: sl(),
      notificationService: sl<FirebaseNotificationService>(),
      permissionService: sl<AppPermissionService>(),
    ),
  );
  sl.registerFactory<PermissionOnboardingBloc>(
    () =>
        PermissionOnboardingBloc(permissionService: sl<AppPermissionService>()),
  );
  sl.registerFactory<ProfileBloc>(
    () => ProfileBloc(
      getProfileUsecase: sl(),
      updateProfileUsecase: sl(),
      authBloc: sl<AuthBloc>(),
    ),
  );
  sl.registerLazySingleton<TrackingBloc>(
    () => TrackingBloc(sendLocationUsecase: sl(), sharedPreferences: sl()),
  );
  sl.registerFactory<ActivationBloc>(
    () => ActivationBloc(
      getActivationRunsUsecase: sl(),
      getActivationSubmissionsUsecase: sl(),
      submitActivationReportUsecase: sl(),
      updateActivationReportUsecase: sl(),
      deleteActivationReportUsecase: sl(),
      pendingReportStore: sl(),
      offlineQueue: sl(),
      authLocalDatasource: sl(),
    ),
  );
  sl.registerFactory<AnalisisBloc>(() => AnalisisBloc());
  sl.registerFactory<PanicBloc>(
    () => PanicBloc(getNearbyMembersUsecase: sl(), sendPanicAlertUsecase: sl()),
  );
  sl.registerFactory<PresensiBloc>(
    () => PresensiBloc(submitPresensiUsecase: sl()),
  );
  sl.registerFactory<RondaBloc>(
    () => RondaBloc(
      submitRondaLaporanUsecase: sl(),
      offlineQueue: sl(),
      authLocalDatasource: sl(),
    ),
  );
  sl.registerFactory<TokohBloc>(
    () => TokohBloc(
      getTokohListUsecase: sl<GetTokohListUsecase>(),
      addTokohUsecase: sl<AddTokohUsecase>(),
      updateTokohUsecase: sl<UpdateTokohUsecase>(),
      deleteTokohUsecase: sl<DeleteTokohUsecase>(),
    ),
  );
  sl.registerFactory<OrganisasiBloc>(
    () => OrganisasiBloc(
      getOrganisasiListUsecase: sl(),
      addOrganisasiUsecase: sl(),
      updateOrganisasiUsecase: sl(),
      deleteOrganisasiUsecase: sl(),
    ),
  );
  sl.registerFactory<InstitusiBloc>(
    () => InstitusiBloc(
      getInstitusiListUsecase: sl<GetInstitusiListUsecase>(),
      addInstitusiUsecase: sl<AddInstitusiUsecase>(),
      updateInstitusiUsecase: sl<UpdateInstitusiUsecase>(),
      deleteInstitusiUsecase: sl<DeleteInstitusiUsecase>(),
      getCategoriesUsecase: sl<GetInstitusiCategoriesUsecase>(),
    ),
  );
  sl.registerFactory<BankSampahBloc>(
    () => BankSampahBloc(
      getReportsUsecase: sl(),
      addReportUsecase: sl(),
      updateReportUsecase: sl(),
      deleteReportUsecase: sl(),
      getLocationsUsecase: sl(),
      addLocationUsecase: sl(),
      offlineQueue: sl(),
      authLocalDatasource: sl(),
    ),
  );
  sl.registerFactory<MijelBloc>(
    () => MijelBloc(
      getDepositsUseCase: sl(),
      getLocationsUseCase: sl(),
      createDepositUseCase: sl(),
      updateDepositUseCase: sl(),
      deleteDepositUseCase: sl(),
      offlineQueue: sl(),
      authLocalDatasource: sl(),
    ),
  );
  sl.registerFactory<MemberDashboardBloc>(
    () => MemberDashboardBloc(getMemberDashboardUsecase: sl()),
  );
  sl.registerFactory<AnnouncementBloc>(() {
    final audience =
        WebDemoSessionStore.instance.activeRole == WebDemoRole.linmas
        ? 'officers'
        : 'public';
    return AnnouncementBloc(
      getAnnouncementsUsecase: sl(),
      audience: audience,
    );
  });
  sl.registerFactory<MainBloc>(() => MainBloc());
  sl.registerFactory<CreateComplaintBloc>(
    () => CreateComplaintBloc(
      createComplaint: sl(),
      updateComplaint: sl(),
      offlineQueue: sl(),
      authLocalDatasource: sl(),
    ),
  );
  sl.registerFactory<MyComplaintListBloc>(
    () =>
        MyComplaintListBloc(getMyComplaints: sl(), getIncidentCategories: sl()),
  );
  sl.registerFactory<ComplaintDetailBloc>(
    () => ComplaintDetailBloc(
      getComplaintDetail: sl(),
      deleteComplaint: sl(),
    ),
  );
  sl.registerFactory<ComplaintListBloc>(
    () => ComplaintListBloc(getComplaints: sl()),
  );
  sl.registerFactory<JagaTanahListBloc>(
    () => JagaTanahListBloc(getMyReports: sl(), getCategories: sl()),
  );
  sl.registerFactory<CreateJagaTanahBloc>(
    () => CreateJagaTanahBloc(
      createReport: sl(),
      updateReport: sl(),
      getCategories: sl(),
      offlineQueue: sl(),
      authLocalDatasource: sl(),
    ),
  );
  sl.registerFactory<JagaTanahDetailBloc>(
    () => JagaTanahDetailBloc(
      getReportDetail: sl(),
      deleteReport: sl(),
    ),
  );
  sl.registerFactory<PipAssistanceBloc>(
    () => PipAssistanceBloc(getRecord: sl(), submitProfile: sl()),
  );
  sl.registerFactory<PipComplaintBloc>(
    () => PipComplaintBloc(
      getComplaints: sl(),
      getComplaintDetail: sl(),
      createComplaint: sl(),
    ),
  );
  sl.registerFactory<LocationPickerBloc>(
    () => LocationPickerBloc(
      getLocationSuggestionsUseCase: sl<GetLocationSuggestionsUseCase>(),
      getAddressFromLatLngUseCase: sl<GetAddressFromLatLngUseCase>(),
      searchCoordinatesUseCase: sl<SearchCoordinatesUseCase>(),
      getCurrentLocationUseCase: sl<GetCurrentLocationUseCase>(),
    ),
  );
  sl.registerFactory<SurveyBloc>(
    () => SurveyBloc(
      getMonthlySurveyStatusUsecase: sl(),
      submitMonthlySurveyUsecase: sl(),
      getSurveyHistoryUsecase: sl(),
      submitApiSurveyAnswersUsecase: sl(),
      getInitialQuizUsecase: sl(),
      submitInitialQuizUsecase: sl(),
    ),
  );
  sl.registerFactory<NotificationBloc>(
    () => NotificationBloc(
      getNotifications: sl(),
      getNotificationCount: sl(),
      markNotificationRead: sl(),
      markAllNotificationsRead: sl(),
    ),
  );
  sl.registerFactory<VoucherListBloc>(
    () => VoucherListBloc(getMyVouchers: sl()),
  );
  sl.registerFactory<RedeemVoucherBloc>(
    () => RedeemVoucherBloc(redeemVoucher: sl()),
  );
  sl.registerFactory<AiChatBloc>(
    () => AiChatBloc(
      getStatus: sl<GetAiChatStatusUsecase>(),
      sendMessage: sl<SendAiChatMessageUsecase>(),
      getSessions: sl<GetAiChatSessionsUsecase>(),
      createSession: sl<CreateAiChatSessionUsecase>(),
      getSessionDetail: sl<GetAiChatSessionDetailUsecase>(),
      renameSession: sl<RenameAiChatSessionUsecase>(),
      deleteSession: sl<DeleteAiChatSessionUsecase>(),
    ),
  );
  sl.registerFactory<LinmasApplicationBloc>(
    () => LinmasApplicationBloc(
      getMyApplicationUsecase: sl<GetMyLinmasApplicationUsecase>(),
      submitApplicationUsecase: sl<SubmitLinmasApplicationUsecase>(),
      activateLinmasRoleUsecase: sl<ActivateLinmasRoleUsecase>(),
      regionsUsecase: sl<GetJagaTanahRegionsUsecase>(),
      offerLocalDatasource: sl<LinmasOfferLocalDatasource>(),
    ),
  );
  sl.registerFactory<DataUpdateBloc>(
    () => DataUpdateBloc(
      getDataUpdateProfileUsecase: sl<GetDataUpdateProfileUsecase>(),
      submitDataUpdateUsecase: sl<SubmitDataUpdateUsecase>(),
      scanKtpUsecase: sl<ScanKtpUsecase>(),
    ),
  );
  sl.registerFactory<BansosBloc>(
    () => BansosBloc(
      getProgramsUsecase: sl<GetBansosProgramsUsecase>(),
      getProgramDetailUsecase: sl<GetBansosProgramDetailUsecase>(),
      searchGiversUsecase: sl<SearchBansosGiversUsecase>(),
      submitReceiptUsecase: sl<SubmitBansosReceiptUsecase>(),
      updateReceiptUsecase: sl<UpdateBansosReceiptUsecase>(),
      deleteReceiptUsecase: sl<DeleteBansosReceiptUsecase>(),
      queueDatasource: sl<OfflineQueueLocalDatasource>(),
      syncCoordinator: sl<OfflineSyncCoordinator>(),
    ),
  );
  sl.registerFactory<JagaIncineratorListBloc>(
    () => JagaIncineratorListBloc(getMyReports: sl()),
  );
  sl.registerFactory<JagaIncineratorFormBloc>(
    () => JagaIncineratorFormBloc(
      getUnits: sl(),
      createReport: sl(),
      updateReport: sl(),
      offlineQueue: sl(),
      authLocalDatasource: sl(),
    ),
  );
  sl.registerFactory<JagaIncineratorDetailBloc>(
    () => JagaIncineratorDetailBloc(
      getReportDetail: sl(),
      deleteReport: sl(),
    ),
  );
  sl.registerFactory<JagaBudidayaIkanListBloc>(
    () => JagaBudidayaIkanListBloc(getMyReports: sl()),
  );
  sl.registerFactory<JagaBudidayaIkanFormBloc>(
    () => JagaBudidayaIkanFormBloc(
      getSites: sl(),
      createReport: sl(),
      updateReport: sl(),
      offlineQueue: sl(),
      authLocalDatasource: sl(),
    ),
  );
  sl.registerFactory<JagaBudidayaIkanDetailBloc>(
    () => JagaBudidayaIkanDetailBloc(
      getReportDetail: sl(),
      deleteReport: sl(),
    ),
  );

  // Seed or clear auth session before runApp and hydrate AuthBloc so the initial
  // route (Splash -> Welcome -> Login on refresh, or authenticated home on deep
  // link) always resolves deterministically.
  final authLocal = sl<AuthLocalDatasource>();
  if (startAuthenticated) {
    final seedUser = store.userForRole(initialRole);
    await authLocal.saveUser(seedUser);
    await authLocal.saveToken('demo-access-token-${initialRole.name}');
    await authLocal.saveRefreshToken('demo-refresh-token-${initialRole.name}');
  } else {
    await authLocal.clearSession();
  }

  final authBloc = sl<AuthBloc>();
  final settled = authBloc.stream
      .firstWhere((state) => state is! AuthInitial && state is! AuthChecking)
      .timeout(const Duration(seconds: 5));
  authBloc.add(const CheckAuthStatusEvent());
  try {
    await settled;
  } catch (e) {
    AppLogger.w('[WEB_DEMO_DI] Initial AuthBloc hydration timed out ($e)');
  }

  AppLogger.i(
    '[WEB_DEMO_DI] Initialized isolated web demo dependencies (role=${initialRole.name}, auth=$startAuthenticated)',
  );
}

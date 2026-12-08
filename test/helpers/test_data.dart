/// Mock data and fixtures for testing.
///
/// This file contains sample data used across multiple test files.
/// Update these values to match your app's data structure.
library;

import 'package:milestone/diagnose_my_injury/model/model.dart';

// ─────────────────────────────────────────────────────
// AUTH TEST DATA
// ─────────────────────────────────────────────────────

const testEmail = 'test@example.com';
const testPassword = 'Test123!@#';
const testToken = 'mock_jwt_token_12345';
const testUuid = 'user_uuid_123';

// ─────────────────────────────────────────────────────
// USER PROFILE TEST DATA
// ─────────────────────────────────────────────────────

const Map<String, dynamic> mockUserProfileJson = {
  'uuid': testUuid,
  'firstName': 'John',
  'lastName': 'Doe',
  'is_email_verified': true,
  'is_profile_completed': true,
};

const Map<String, dynamic> mockUserProfileWithTokenJson = {
  'uuid': testUuid,
  'access_token': testToken,
  'firstName': 'John',
  'lastName': 'Doe',
  'is_email_verified': true,
  'is_profile_completed': true,
};

// ─────────────────────────────────────────────────────
// API RESPONSE TEST DATA
// ─────────────────────────────────────────────────────

const Map<String, dynamic> mockSuccessResponse = {
  'result': true,
  'message': 'Success',
  'payload': mockUserProfileWithTokenJson,
};

const Map<String, dynamic> mockFailureResponse = {
  'result': false,
  'message': 'Invalid credentials',
  'error': 'INVALID_CREDENTIALS',
};

const Map<String, dynamic> mockValidationErrorResponse = {
  'result': false,
  'message': 'Validation failed',
  'errors': {
    'email': ['Email is required'],
    'password': ['Password must be at least 8 characters'],
  },
};

// ─────────────────────────────────────────────────────
// REQUEST TEST DATA
// ─────────────────────────────────────────────────────

const Map<String, dynamic> mockLoginRequest = {
  'email': testEmail,
  'password': testPassword,
  'device_id': 'test_device_123',
  'device_platform': 'iOS',
};

const Map<String, dynamic> mockRegisterRequest = {
  'email': testEmail,
  'password': testPassword,
  'first_name': 'John',
  'last_name': 'Doe',
  'phone': '+1234567890',
  'device_id': 'test_device_123',
  'device_platform': 'iOS',
};

// ─────────────────────────────────────────────────────
// DIAGNOSE MY INJURY TEST DATA
// ─────────────────────────────────────────────────────

const testDiagnosisOptions = [
  DiagnosisOption('left', 'Left'),
  DiagnosisOption('right', 'Right', description: 'Right side only'),
  DiagnosisOption('both', 'Both'),
];

const testReviewAnswers = {
  'Region': 'Knee',
  'Location': '   ',
  'Side': 'Left',
};

// ─────────────────────────────────────────────────────
// NETWORK TEST DATA
// ─────────────────────────────────────────────────────

const Map<String, dynamic> testApiSuccessJson = {
  'result': true,
  'message': 'OK',
  'payload': {'id': 1},
  'paginator': {
    'current_page': '2',
    'per_page': 10,
    'from': 11,
    'to': 20,
    'total': 35,
    'last_page': 4,
    'next_page_url': 'https://example.invalid/items?page=3',
  },
};

const Map<String, dynamic> testApiFailureJson = {'result': false, 'message': 'Invalid credentials'};

// ─────────────────────────────────────────────────────
// SESSION TEST DATA
// ─────────────────────────────────────────────────────

const Map<String, dynamic> testSessionJson = {
  'id': testUuid,
  'access_token': testToken,
  'created_at': '2026-01-06T12:00:00.000',
  'is_email_verified': true,
  'is_profile_completed': true,
};

// ─────────────────────────────────────────────────────
// ENVIRONMENT TEST DATA
// ─────────────────────────────────────────────────────

const testEnvString = 'BASE_URL=https://example.invalid\nAPI_KEY=test-key\nSESSION_KEY=session';

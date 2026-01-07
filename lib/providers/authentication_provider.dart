import 'dart:convert';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants.dart';
import '../models/user_model.dart';
import '../utilities/global_methods.dart';


class AuthenticationProvider extends ChangeNotifier {
  bool _isLoading = false;
  bool _isSuccessful = false;
  String? _uid;
  String? _phoneNumber;
  UserModel? _userModel;

  bool get isLoading => _isLoading;
  bool get isSuccessful => _isSuccessful;
  String? get uid => _uid;
  String? get phoneNumber => _phoneNumber;
  UserModel? get userModel => _userModel;

  late final FirebaseAuth _auth = FirebaseAuth.instance;
  late final FirebaseStorage _storage = FirebaseStorage.instance;
  late final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Check authentication state
  Future<bool> checkAuthenticationState() async {
    await Future.delayed(const Duration(seconds: 2));
    
    try {
      final currentUser = _auth.currentUser;

      if (currentUser != null) {
        _uid = currentUser.uid;
        await getUserDataFromFireStore();
        await saveUserDataToSharedPreferences();
        notifyListeners();
        return true;
      } else {
        return false;
      }
    } catch (e) {
      // Firebase not initialized (e.g., on Linux), return false
      debugPrint('Firebase not available: $e');
      return false;
    }
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setSuccessful(bool successful) {
    _isSuccessful = successful;
    notifyListeners();
  }

  Future<bool> checkUserExists(String uid) async {
    try {
      DocumentSnapshot documentSnapshot =
          await _firestore.collection(Constants.users).doc(uid).get();
      return documentSnapshot.exists;
    } catch (e) {
      debugPrint('Error checking user existence: $e');
      return false;
    }
  }

  Future<void> getUserDataFromFireStore() async {
    try {
      if (_uid == null) return;

      DocumentSnapshot documentSnapshot =
          await _firestore.collection(Constants.users).doc(_uid).get();
      if (documentSnapshot.exists) {
        _userModel =
            UserModel.fromMap(documentSnapshot.data() as Map<String, dynamic>);
      } else {
        _userModel = null;
      }
      notifyListeners();
    } catch (e) {
      debugPrint('Error getting user data from Firestore: $e');
    }
  }

  Future<void> saveUserDataToSharedPreferences() async {
    if (_userModel != null) {
      try {
        SharedPreferences sharedPreferences =
            await SharedPreferences.getInstance();
        await sharedPreferences.setString(
            Constants.userModel, jsonEncode(_userModel!.toMap()));
      } catch (e) {
        debugPrint('Error saving user data to shared preferences: $e');
      }
    } else {
      debugPrint(
          'UserModel is null, cannot save user data to shared preferences');
    }
  }

  Future<void> getUserDataFromSharedPreferences() async {
    try {
      SharedPreferences sharedPreferences =
          await SharedPreferences.getInstance();
      String userModelString =
          sharedPreferences.getString(Constants.userModel) ?? '';
      if (userModelString.isNotEmpty) {
        _userModel = UserModel.fromMap(jsonDecode(userModelString));
        _uid = _userModel!.uid;
        notifyListeners();
      } else {
        debugPrint('User data not found in shared preferences');
      }
    } catch (e) {
      debugPrint('Error getting user data from shared preferences: $e');
    }
  }

  Future<void> signInWithPhoneNumber({
    required String phoneNumber,
    required BuildContext context,
  }) async {
    _setLoading(true);

    try {
      await _auth.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        verificationCompleted: (PhoneAuthCredential credential) async {
          try {
            final userCredential = await _auth.signInWithCredential(credential);
            _uid = userCredential.user?.uid;
            _phoneNumber = userCredential.user?.phoneNumber;
            _setSuccessful(true);
          } catch (error) {
            _setSuccessful(false);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Error signing in: $error')),
            );
          } finally {
            _setLoading(false);
          }
        },
        verificationFailed: (FirebaseAuthException e) {
          _setSuccessful(false);
          _setLoading(false);
          showSnackBar(context, e.message ?? 'Verification failed');
        },
        codeSent: (String verificationId, int? resendToken) {
          _setLoading(false);
          Navigator.of(context).pushNamed(
            Constants.otpScreen,
            arguments: {
              Constants.verificationId: verificationId,
              Constants.phoneNumber: phoneNumber,
            },
          );
        },
        codeAutoRetrievalTimeout: (String verificationId) {},
      );
    } catch (e) {
      _setSuccessful(false);
      _setLoading(false);
      showSnackBar(context, 'Error during phone number verification: $e');
    }
  }

  Future<void> verifyOtpCode({
    required String otpCode,
    required BuildContext context,
    required String verificationId,
    required Function onSuccess,
  }) async {
    _setLoading(true);

    try {
      final credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: otpCode,
      );

      final userCredential = await _auth.signInWithCredential(credential);
      _setSuccessful(true);
      onSuccess();
      _phoneNumber = userCredential.user?.phoneNumber;
      _uid = userCredential.user?.uid;
    } catch (e) {
      _setSuccessful(false);
      showSnackBar(context, 'Error verifying OTP code: $e');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> saveUserDataToFireStore({
    required UserModel userModel,
    required File? fileImage,
    required Function onSuccess,
    required Function onFail,
  }) async {
    _setLoading(true);

    try {
      if (fileImage != null) {
        String imageUrl = await storeFileToStorage(
            file: fileImage,
            reference: '${Constants.userImages}/${userModel.uid}');

        userModel.image = imageUrl;
      }

      userModel.lastSeen = DateTime.now().microsecondsSinceEpoch.toString();
      userModel.createdAt = DateTime.now().microsecondsSinceEpoch.toString();

      _userModel = userModel;
      _uid = userModel.uid;

      await _firestore
          .collection(Constants.users)
          .doc(userModel.uid)
          .set(userModel.toMap());

      onSuccess();
    } on FirebaseException catch (e) {
      onFail('Error saving user data to Firestore: ${e.message}');
    } catch (e) {
      onFail('Unknown error: $e');
    } finally {
      _setLoading(false);
    }
  }

  Future<String> storeFileToStorage({
    required File file,
    required String reference,
  }) async {
    try {
      UploadTask uploadTask = _storage.ref().child(reference).putFile(file);
      TaskSnapshot taskSnapshot = await uploadTask;
      String fileUrl = await taskSnapshot.ref.getDownloadURL();
      return fileUrl;
    } catch (e) {
      debugPrint('Error uploading file to storage: $e');
      rethrow;
    }
  }

  // Get user stream
  Stream<DocumentSnapshot> userStream({required String userID}) {
    return _firestore.collection(Constants.users).doc(userID).snapshots();
  }

  // Get all users stream
  Stream<QuerySnapshot> getAllUsersStream({required String userID}) {
    return FirebaseFirestore.instance
        .collection(Constants.users)
        .where('uid', isNotEqualTo: userID) // exclude current user
        .snapshots();
  }

  Future<void> logout() async {
    try {
      await _auth.signOut();
      SharedPreferences sharedPreferences =
          await SharedPreferences.getInstance();
      await sharedPreferences.clear();
      _uid = null;
      _userModel = null;
      notifyListeners();
    } catch (e) {
      debugPrint('Error during logout: $e');
    }
  }

  Future<void> cancelFriendRequest({required String friendID}) async {
    try {
      await _firestore.collection(Constants.users).doc(friendID).update({
        Constants.friendRequestsUIDs: FieldValue.arrayRemove([_uid]),
      });

      await _firestore.collection(Constants.users).doc(friendID).update({
        Constants.sentFriendRequestsUIDs: FieldValue.arrayRemove([friendID]),
      });
    } on FirebaseException catch (e) {
      debugPrint('Error canceling friend request: ${e.message}');
    } catch (e) {
      debugPrint('Unknown error while canceling friend request: $e');
    }
  }

  //send friend request
  Future<void> sendFriendRequest({
    required String friendID,
  }) async {
    try {
      // add our uid to friends request list
      await _firestore.collection(Constants.users).doc(friendID).update({
        Constants.friendRequestsUIDs: FieldValue.arrayUnion([friendID]),
      });

      // add friend uid to our friend requests sent list
      await _firestore.collection(Constants.users).doc(_uid).update({
        Constants.sentFriendRequestsUIDs: FieldValue.arrayUnion([friendID]),
      });
    } on FirebaseException catch (e) {
      debugPrint('Error sending friend request: ${e.message}');
    } catch (e) {
      debugPrint('Unknown error while sending friend request: $e');
    }
  }

  //accept friend request
  Future<void> acceptFriendRequest({required String friendID}) async {
    // add our uid to friends list
    await _firestore.collection(Constants.users).doc(friendID).update({
      Constants.friendsUIDs: FieldValue.arrayUnion([_uid]),
    });

    // add friend uid to our friends list
    await _firestore.collection(Constants.users).doc(_uid).update({
      Constants.friendsUIDs: FieldValue.arrayUnion([friendID]),
    });

    // remove our uid from friends request list
    await _firestore.collection(Constants.users).doc(friendID).update({
      Constants.sentFriendRequestsUIDs: FieldValue.arrayRemove([_uid]),
    });

    // remove friend uid from our friend requests sent list
    await _firestore.collection(Constants.users).doc(_uid).update({
      Constants.friendRequestsUIDs: FieldValue.arrayRemove([friendID]),
    });
  }

// get a list of friends
  Future<List<UserModel>> getFriendsList(String uid) async {
    List<UserModel> friendsList = [];

    DocumentSnapshot documentSnapshot =
        await _firestore.collection(Constants.users).doc(uid).get();

    List<dynamic> friendsUIDs = documentSnapshot.get(Constants.friendsUIDs);

    for (String friendUID in friendsUIDs) {
      DocumentSnapshot documentSnapshot =
          await _firestore.collection(Constants.users).doc(friendUID).get();
      UserModel friend =
          UserModel.fromMap(documentSnapshot.data() as Map<String, dynamic>);
      friendsList.add(friend);
    }

    return friendsList;
  }

  // get a list of friend requests
  Future<List<UserModel>> getFriendRequestsList(String uid) async {
    List<UserModel> friendRequestsList = [];
    DocumentSnapshot documentSnapshot =
        await _firestore.collection(Constants.users).doc(uid).get();
    List<dynamic> friendRequestsUIDs =
        documentSnapshot.get(Constants.friendRequestsUIDs);
    for (String friendRequestUID in friendRequestsUIDs) {
      DocumentSnapshot documentSnapshot = await _firestore
          .collection(Constants.users)
          .doc(friendRequestUID)
          .get();
      UserModel friendRequest =
          UserModel.fromMap(documentSnapshot.data() as Map<String, dynamic>);
      friendRequestsList.add(friendRequest);
    }
    return friendRequestsList;
  }

  // remove friend
  Future <void> removeFriend({required String friendID}) async {
    // remove our uid from friends list
    await _firestore.collection(Constants.users).doc(friendID).update({
      Constants.friendsUIDs: FieldValue.arrayRemove([_uid]),
    });
    // remove friend uid from our friends list
    await _firestore.collection(Constants.users).doc(_uid).update({
      Constants.friendsUIDs: FieldValue.arrayRemove([friendID]),
    });
  }
}


const { onCall, HttpsError } = require("firebase-functions/v2/https");
const { initializeApp } = require("firebase-admin/app");
const { getAuth } = require("firebase-admin/auth");
const {
    getFirestore,
    FieldValue,
} = require("firebase-admin/firestore");

initializeApp();

const db = getFirestore();
const auth = getAuth();

exports.createStudent = onCall(
    {
        region: "asia-south1",
    },
    async (request) => {
        // 1. Verify admin login
        if (!request.auth) {
            throw new HttpsError(
                "unauthenticated",
                "Please login as admin first."
            );
        }

        const adminUid = request.auth.uid;

        // 2. Verify admin role and active status
        const adminDoc = await db
            .collection("admins")
            .doc(adminUid)
            .get();

        if (
            !adminDoc.exists ||
            adminDoc.data().role !== "admin" ||
            adminDoc.data().active !== true
        ) {
            throw new HttpsError(
                "permission-denied",
                "Only active admins can create student accounts."
            );
        }

        // 3. Receive student information
        const {
            name,
            email,
            password,
            studentId,
            department,
            semester,
        } = request.data || {};

        const cleanName = String(name || "").trim();
        const cleanEmail = String(email || "").trim().toLowerCase();
        const cleanStudentId = String(studentId || "").trim();
        const cleanDepartment = String(department || "").trim();
        const cleanSemester = String(semester || "").trim();

        if (
            !cleanName ||
            !cleanEmail ||
            !cleanStudentId ||
            !cleanDepartment ||
            !cleanSemester ||
            typeof password !== "string" ||
            password.length < 8
        ) {
            throw new HttpsError(
                "invalid-argument",
                "Please provide all student details. Password must be at least 8 characters."
            );
        }

        let createdUser = null;

        try {
            // 4. Check duplicate student ID
            const existingStudent = await db
                .collection("students")
                .where("studentId", "==", cleanStudentId)
                .limit(1)
                .get();

            if (!existingStudent.empty) {
                throw new HttpsError(
                    "already-exists",
                    "This Student ID is already registered."
                );
            }

            // 5. Create Firebase Authentication account
            createdUser = await auth.createUser({
                email: cleanEmail,
                password: password,
                displayName: cleanName,
                emailVerified: false,
                disabled: false,
            });

            // 6. Save student profile in Firestore
            await db
                .collection("students")
                .doc(createdUser.uid)
                .set({
                    uid: createdUser.uid,
                    name: cleanName,
                    email: cleanEmail,
                    studentId: cleanStudentId,
                    department: cleanDepartment,
                    semester: cleanSemester,
                    role: "student",
                    status: "Active",
                    mustChangePassword: true,
                    createdAt: FieldValue.serverTimestamp(),
                });

            return {
                success: true,
                message: "Student account created successfully.",
                uid: createdUser.uid,
                studentId: cleanStudentId,
            };
        } catch (error) {
            // Roll back Auth account if Firestore save fails
            if (createdUser) {
                try {
                    await auth.deleteUser(createdUser.uid);
                } catch (rollbackError) {
                    console.error("Account rollback failed:", rollbackError);
                }
            }

            if (error instanceof HttpsError) {
                throw error;
            }

            console.error("Create student error:", error);

            if (error.code === "auth/email-already-exists") {
                throw new HttpsError(
                    "already-exists",
                    "This email is already registered."
                );
            }

            throw new HttpsError(
                "internal",
                "Unable to create student account. Please try again."
            );
        }
    }
);

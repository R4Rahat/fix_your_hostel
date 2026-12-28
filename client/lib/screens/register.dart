import 'package:client/screens/admin/tabs.dart';
import 'package:client/screens/hosteller/hosteller_tabs.dart';
import 'package:client/screens/hosteller/wait.dart';
import 'package:client/services/auth.dart';
import 'package:client/theme/app_colors.dart';
import 'package:client/core/storage/token_storage.dart';
import 'package:client/core/storage/user_storage.dart';
import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

class Register extends StatefulWidget {
  const Register({super.key});

  @override
  State<Register> createState() => _RegisterState();
}

class _RegisterState extends State<Register> {
  final _form = GlobalKey<FormState>();

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passController = TextEditingController();
  final TextEditingController confirmPassController = TextEditingController();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController rollNoController = TextEditingController();
  final TextEditingController hostelBlockController = TextEditingController();
  final TextEditingController roomNoController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  bool hidePassword = true;
  bool hideConfirmPassword = true;
  bool isLogin = true;
  bool isLoading = false;

  @override
  void dispose() {
    emailController.dispose();
    passController.dispose();
    confirmPassController.dispose();
    nameController.dispose();
    rollNoController.dispose();
    hostelBlockController.dispose();
    roomNoController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  void _submit() async {
    if (isLoading) return;

    final isValidated = _form.currentState?.validate() ?? false;
    if (!isValidated) return;

    _form.currentState!.save();
    setState(() => isLoading = true);

    try {
      if (isLogin) {
        final credentials = {
          'email': emailController.text.trim(),
          'password': passController.text.trim(),
        };

        final response = await Auth.login(credentials);

        if (!mounted) return;

        if (response.isNotEmpty) {
          if (response['message'] == "Login successfull") {
            await TokenStorage.save(response["token"]);
            await UserStorage.saveUser(response["user"]);
            if (!mounted) return;

            if (response["user"]?["role"] == "admin") {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (ctx) => const Tabs()),
              );
            } else {
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (ctx) => const HostellerTabs()),
              );
            }
            return;
          }

          if (response['message'] == "You are not approved yet") {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (ctx) => const Wait()),
              (route) => false,
            );
            return;
          }
        }

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Login failed. Please check your credentials.'),
            backgroundColor: AppColors.errorContainer,
          ),
        );
      } else {
        final userCredentials = {
          'name': nameController.text.trim(),
          'email': emailController.text.trim(),
          'password': passController.text.trim(),
          'hostelBlock': hostelBlockController.text.trim(),
          'roomNumber': roomNoController.text.trim(),
          'rollNo': rollNoController.text.trim(),
          'phone': phoneController.text.trim(),
        };

        final response = await Auth.register(userCredentials);

        if (!mounted) return;

        if (response.isNotEmpty) {
          if (!mounted) return;
          Navigator.of(
            context,
          ).push(MaterialPageRoute(builder: (ctx) => const Wait()));
          return;
        }

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Registration failed. Please try again.'),
            backgroundColor: AppColors.errorContainer,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;

        final shouldExit = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            backgroundColor: AppColors.surfaceContainerHigh,
            title: Text(
              "Exit App",
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w700,
                color: AppColors.onSurface,
              ),
            ),
            content: Text(
              "Are you sure you want to exit?",
              style: GoogleFonts.plusJakartaSans(
                color: AppColors.onSurfaceVariant,
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: Text(
                  "No",
                  style: GoogleFonts.plusJakartaSans(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryAccent,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: () => Navigator.of(ctx).pop(true),
                child: Text(
                  "Yes",
                  style: GoogleFonts.plusJakartaSans(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        );

        if (!mounted) return;
        if (shouldExit == true) {
          Navigator.pop(context);
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.surfaceCanvas,
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 840;
              final isShortScreen = constraints.maxHeight < 640;

              return Center(
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.symmetric(
                    horizontal: isWide
                        ? 32
                        : (constraints.maxWidth > 480 ? 24 : 16),
                    vertical: isShortScreen ? 12 : 24,
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: isWide ? 980 : 460,
                      minHeight: constraints.maxHeight > 60
                          ? constraints.maxHeight - 60
                          : 0,
                    ),
                    child: Center(
                      child: isWide
                          ? _buildWideLayout(context, isShortScreen)
                          : _buildCompactLayout(context, isShortScreen),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // WIDE LAYOUT (Desktop, Tablet Landscape, Web)
  // ---------------------------------------------------------------------------
  Widget _buildWideLayout(BuildContext context, bool isShort) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: AppColors.outlineVariant.withValues(alpha: 0.35),
          width: 0.8,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.35),
            blurRadius: 32,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Left side: Branding & Hero Info
          Expanded(
            flex: 5,
            child: Container(
              padding: EdgeInsets.all(isShort ? 28 : 40),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainerLow,
                borderRadius: const BorderRadius.horizontal(
                  left: Radius.circular(24),
                ),
                border: Border(
                  right: BorderSide(
                    color: AppColors.outlineVariant.withValues(alpha: 0.25),
                    width: 0.8,
                  ),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: isShort ? 60 : 72,
                    height: isShort ? 60 : 72,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: AppColors.primaryAccent.withValues(alpha: 0.3),
                        width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primaryAccent.withValues(
                            alpha: 0.15,
                          ),
                          blurRadius: 16,
                        ),
                      ],
                    ),
                    child: Image.asset('assets/hotel.png', fit: BoxFit.contain),
                  ),
                  SizedBox(height: isShort ? 16 : 24),
                  Text(
                    "Fix Your Hostel",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: isShort ? 24 : 30,
                      fontWeight: FontWeight.w800,
                      color: AppColors.onSurface,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Hostel governance, maintenance & grievance management simplified for campus students and administrators.",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      height: 1.5,
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                  SizedBox(height: isShort ? 20 : 32),
                  _buildFeatureBullet(
                    icon: Icons.flash_on_rounded,
                    title: "Instant Grievance Logging",
                    subtitle:
                        "Raise issues directly to room and hostel wardens.",
                  ),
                  const SizedBox(height: 14),
                  _buildFeatureBullet(
                    icon: Icons.track_changes_rounded,
                    title: "Live Status & Tracking",
                    subtitle: "Real-time progression from Pending to Resolved.",
                  ),
                  const SizedBox(height: 14),
                  _buildFeatureBullet(
                    icon: Icons.verified_user_outlined,
                    title: "Verified Student Approvals",
                    subtitle: "Secure hostel access authenticated per block.",
                  ),
                ],
              ),
            ),
          ),

          // Right side: Auth Form
          Expanded(
            flex: 6,
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isShort ? 28 : 40,
                vertical: isShort ? 24 : 36,
              ),
              child: _buildFormContent(context, isWideForm: true),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureBullet({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: AppColors.primaryAccent.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: AppColors.primaryAccent.withValues(alpha: 0.3),
              width: 0.8,
            ),
          ),
          child: Icon(icon, size: 18, color: AppColors.primary),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.onSurface,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 12,
                  color: AppColors.onSurfaceVariant.withValues(alpha: 0.85),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // COMPACT LAYOUT (Mobile, Small Tablet Portrait, Foldable)
  // ---------------------------------------------------------------------------
  Widget _buildCompactLayout(BuildContext context, bool isShort) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.outlineVariant.withValues(alpha: 0.35),
          width: 0.8,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: 20,
          vertical: isShort ? 16 : 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Top App Logo & Title
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: isShort ? 42 : 50,
                  height: isShort ? 42 : 50,
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: AppColors.primaryAccent.withValues(alpha: 0.25),
                      width: 0.8,
                    ),
                  ),
                  child: Image.asset('assets/hotel.png', fit: BoxFit.contain),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Fix Your Hostel",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: isShort ? 19 : 22,
                        fontWeight: FontWeight.w800,
                        color: AppColors.onSurface,
                        letterSpacing: -0.3,
                      ),
                    ),
                    Text(
                      "Campus Grievance Suite",
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            SizedBox(height: isShort ? 14 : 20),

            // Form container
            _buildFormContent(context, isWideForm: false),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // FORM CONTENT (Shared between wide & compact layouts)
  // ---------------------------------------------------------------------------
  Widget _buildFormContent(BuildContext context, {required bool isWideForm}) {
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Section header
          Text(
            isLogin ? "Sign In" : "Create Account",
            style: GoogleFonts.plusJakartaSans(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: AppColors.onSurface,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            isLogin
                ? "Enter your credentials to access your dashboard"
                : "Fill in your room details to create a student account",
            style: GoogleFonts.plusJakartaSans(
              fontSize: 12,
              color: AppColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 18),

          // Fields when registering
          if (!isLogin) ...[
            // Name field
            _buildTextFormField(
              controller: nameController,
              label: 'Full Name',
              hint: 'Your Name',
              icon: Icons.person_outline_rounded,
              textInputAction: TextInputAction.next,
              validator: (value) {
                if (value == null || value.trim().isEmpty || value.length < 4) {
                  return 'Name must contain at least 4 characters';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            _buildTextFormField(
              controller: phoneController,
              label: 'Phone Number',
              hint: '+916665558886',
              icon: Icons.call_outlined,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              validator: (value) {
                if (value == null ||
                    value.trim().isEmpty ||
                    value.length < 10) {
                  return 'Enter a valid phone number';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
          ],

          // Email field
          _buildTextFormField(
            controller: emailController,
            label: 'Email address',
            hint: 'student@campus.edu',
            icon: Icons.mail_outline_rounded,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            validator: (value) {
              if (value == null ||
                  value.trim().isEmpty ||
                  !value.contains('@')) {
                return 'Enter a valid email address';
              }
              return null;
            },
          ),
          const SizedBox(height: 12),
          // Password & Confirm Password
          if (!isLogin && isWideForm)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _buildPasswordField()),
                const SizedBox(width: 12),
                Expanded(child: _buildConfirmPasswordField()),
              ],
            )
          else ...[
            _buildPasswordField(),
            if (!isLogin) ...[
              const SizedBox(height: 12),
              _buildConfirmPasswordField(),
            ],
          ],

          // Registration extra fields: Roll No, Hostel Block & Room No
          if (!isLogin) ...[
            const SizedBox(height: 12),
            _buildTextFormField(
              controller: rollNoController,
              label: 'Roll No',
              hint: 'e.g. 21BCE1024',
              icon: Icons.badge_outlined,
              textInputAction: TextInputAction.next,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Enter your roll number';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),

            // Hostel Block & Room Number in responsive Row
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 5,
                  child: _buildTextFormField(
                    controller: hostelBlockController,
                    label: 'Block',
                    hint: 'e.g. Block B',
                    icon: Icons.apartment_outlined,
                    textInputAction: TextInputAction.next,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Required';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 5,
                  child: _buildTextFormField(
                    controller: roomNoController,
                    label: 'Room No',
                    hint: 'e.g. 204',
                    icon: Icons.meeting_room_outlined,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => _submit(),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Required';
                      }
                      return null;
                    },
                  ),
                ),
              ],
            ),
          ],

          const SizedBox(height: 22),

          // Submit Button
          SizedBox(
            height: 48,
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                backgroundColor: AppColors.primaryAccent,
                foregroundColor: Colors.white,
                elevation: 0,
              ),
              onPressed: isLoading ? null : _submit,
              child: isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        color: Colors.white,
                      ),
                    )
                  : Text(
                      isLogin ? 'Sign In' : 'Create Account',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.2,
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 16),

          // Switch between Login and Sign Up
          Center(
            child: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              alignment: WrapAlignment.center,
              children: [
                Text(
                  isLogin
                      ? "Don't have an account?"
                      : "Already have an account?",
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 13,
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
                const SizedBox(width: 6),
                TextButton(
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 2,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  onPressed: () {
                    _form.currentState?.reset();
                    setState(() {
                      isLogin = !isLogin;
                    });
                  },
                  child: Text(
                    isLogin ? "SIGN UP" : "LOG IN",
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary,
                      letterSpacing: 0.3,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // HELPER FORM FIELDS
  // ---------------------------------------------------------------------------
  Widget _buildPasswordField() {
    return _buildTextFormField(
      controller: passController,
      label: 'Password',
      hint: '••••••••',
      icon: Icons.lock_outline_rounded,
      obscureText: hidePassword,
      textInputAction: isLogin ? TextInputAction.done : TextInputAction.next,
      onFieldSubmitted: isLogin ? (_) => _submit() : null,
      suffixIcon: IconButton(
        icon: Icon(
          hidePassword
              ? Icons.visibility_off_outlined
              : Icons.visibility_outlined,
          size: 19,
          color: AppColors.outline,
        ),
        onPressed: () => setState(() => hidePassword = !hidePassword),
      ),
      validator: (value) {
        if (value == null || value.length < 6) {
          return 'Password must be at least 6 characters';
        }
        return null;
      },
    );
  }

  Widget _buildConfirmPasswordField() {
    return _buildTextFormField(
      controller: confirmPassController,
      label: 'Confirm Password',
      hint: '••••••••',
      icon: Icons.lock_outline_rounded,
      obscureText: hideConfirmPassword,
      textInputAction: TextInputAction.next,
      suffixIcon: IconButton(
        icon: Icon(
          hideConfirmPassword
              ? Icons.visibility_off_outlined
              : Icons.visibility_outlined,
          size: 19,
          color: AppColors.outline,
        ),
        onPressed: () =>
            setState(() => hideConfirmPassword = !hideConfirmPassword),
      ),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Confirm your password';
        }
        if (value != passController.text) {
          return 'Passwords do not match';
        }
        return null;
      },
    );
  }

  Widget _buildTextFormField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    bool obscureText = false,
    TextInputType keyboardType = TextInputType.text,
    TextInputAction? textInputAction,
    Widget? suffixIcon,
    ValueChanged<String>? onFieldSubmitted,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      onFieldSubmitted: onFieldSubmitted,
      style: GoogleFonts.plusJakartaSans(
        fontSize: 14,
        color: AppColors.onSurface,
      ),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.plusJakartaSans(
          fontSize: 13,
          color: AppColors.onSurfaceVariant,
        ),
        hintText: hint,
        hintStyle: GoogleFonts.plusJakartaSans(
          fontSize: 13,
          color: AppColors.outline.withValues(alpha: 0.6),
        ),
        filled: true,
        fillColor: AppColors.surfaceContainerLow,
        prefixIcon: Icon(icon, size: 18, color: AppColors.outline),
        suffixIcon: suffixIcon,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: AppColors.outlineVariant.withValues(alpha: 0.3),
            width: 0.8,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(
            color: AppColors.outlineVariant.withValues(alpha: 0.3),
            width: 0.8,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: AppColors.primaryAccent,
            width: 1.4,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: AppColors.errorAccent,
            width: 1.0,
          ),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(
            color: AppColors.errorAccent,
            width: 1.4,
          ),
        ),
        errorStyle: GoogleFonts.plusJakartaSans(
          fontSize: 11,
          color: AppColors.errorAccent,
        ),
      ),
      validator: validator,
    );
  }
}

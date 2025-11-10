import 'dart:math';
import 'dart:ui';

import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_barcode_scanner/flutter_barcode_scanner.dart';

import '../theme/app_theme.dart';
import '../utils/auth_helper.dart';
import 'register_screen_new.dart';

/// 🌌 QUANTUM REALM - Digital Nigeria 2025
/// A mind-blowing fusion of quantum physics, neural networks, and holographic interfaces
/// that will make users stare in wonder at Africa's digital transformation.
class LoginScreenPremium extends StatefulWidget {
	const LoginScreenPremium({super.key});

	@override
	State<LoginScreenPremium> createState() => _LoginScreenPremiumState();
}

class _LoginScreenPremiumState extends State<LoginScreenPremium>
		with TickerProviderStateMixin {
	final _formKey = GlobalKey<FormState>();
	final _emailController = TextEditingController();
	final _passwordController = TextEditingController();

	bool _isLoading = false;
	bool _obscurePassword = true;
	bool _rememberMe = false;

	late final AnimationController _quantumController;
	late final AnimationController _hologramController;
	late final AnimationController _neuralController;
	late final AnimationController _contentController;

	@override
	void initState() {
		super.initState();
		_quantumController = AnimationController(
			vsync: this,
			duration: const Duration(seconds: 20),
		)..repeat();

		_hologramController = AnimationController(
			vsync: this,
			duration: const Duration(seconds: 12),
		)..repeat(reverse: true);

		_neuralController = AnimationController(
			vsync: this,
			duration: const Duration(seconds: 15),
		)..repeat();

		_contentController = AnimationController(
			vsync: this,
			duration: const Duration(milliseconds: 1200),
		)..forward();
	}

	@override
	void dispose() {
		_quantumController.dispose();
		_hologramController.dispose();
		_neuralController.dispose();
		_contentController.dispose();
		_emailController.dispose();
		_passwordController.dispose();
		super.dispose();
	}

	Future<void> _handleLogin() async {
		if (!_formKey.currentState!.validate()) return;

		setState(() => _isLoading = true);
		try {
			final result = await AuthHelper.login(
				_emailController.text.trim(),
				_passwordController.text,
			);

			if (!mounted) return;

			if (result['success']) {
				Navigator.pushReplacementNamed(context, '/home');
			} else {
				_showSnackBar(result['message'] ?? 'Login failed. Please try again.', isError: true);
			}
		} catch (e) {
			_showSnackBar('Network error. Please check your connection.', isError: true);
		} finally {
			if (mounted) setState(() => _isLoading = false);
		}
	}

	Future<void> _scanQRCode() async {
		try {
			final barcode = await FlutterBarcodeScanner.scanBarcode(
				'#00B140',
				'Cancel',
				true,
				ScanMode.QR,
			);

			if (!mounted || barcode == '-1') return;

			setState(() => _isLoading = true);
			final result = await AuthHelper.loginWithQR(barcode);

			if (!mounted) return;

			if (result['success']) {
				Navigator.pushReplacementNamed(context, '/home');
			} else {
				_showSnackBar(result['message'] ?? 'Invalid QR code', isError: true);
			}
		} catch (e) {
			_showSnackBar('Unable to scan QR code right now.', isError: true);
		} finally {
			if (mounted) setState(() => _isLoading = false);
		}
	}

	void _showSnackBar(String message, {bool isError = false}) {
		ScaffoldMessenger.of(context).showSnackBar(
			SnackBar(
				content: Text(message),
				backgroundColor: isError ? AppTheme.error : AppTheme.success,
				behavior: SnackBarBehavior.floating,
				shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
			),
		);
	}

	@override
	Widget build(BuildContext context) {
		final size = MediaQuery.of(context).size;
		final isWide = size.width >= 1100;

		return Scaffold(
			body: Stack(
				children: [
					// 🌌 Quantum Field Background
					const _QuantumField(),

					// 🧠 Neural Network Overlay
					const _NeuralNetworkOverlay(),

					// ✨ Light Rays
					const _LightRays(),

					SafeArea(
						child: Center(
							child: Padding(
								padding: EdgeInsets.symmetric(
									horizontal: isWide ? AppTheme.space64 : AppTheme.space24,
									vertical: AppTheme.space32,
								),
								child: LayoutBuilder(
									builder: (context, constraints) {
										if (isWide) {
											return Row(
												mainAxisAlignment: MainAxisAlignment.center,
												children: [
													Expanded(child: _buildQuantumPanel()),
													const SizedBox(width: AppTheme.space40),
													Expanded(child: _buildHolographicLogin()),
												],
											);
										}

										return SingleChildScrollView(
											child: Column(
												mainAxisSize: MainAxisSize.min,
												children: [
													_buildQuantumPanel(isCompact: true),
													const SizedBox(height: AppTheme.space32),
													_buildHolographicLogin(),
												],
											),
										);
									},
								),
							),
						),
					),
				],
			),
		);
	}

	Widget _buildHolographicLogin() {
		return FadeTransition(
			opacity: CurvedAnimation(
				parent: _contentController,
				curve: const Interval(0.25, 1, curve: Curves.easeOut),
			),
			child: Stack(
				alignment: Alignment.center,
				children: [
					// Holographic glow effect
					AnimatedBuilder(
						animation: _hologramController,
						builder: (context, child) {
							final scale = 1.08 + sin(_hologramController.value * 2 * pi) * 0.06;
							final opacity = 0.15 + sin(_hologramController.value * 2 * pi) * 0.08;
							return Transform.scale(
								scale: scale,
								child: Container(
									height: 480,
									width: 480,
									decoration: BoxDecoration(
										shape: BoxShape.circle,
										gradient: RadialGradient(
											colors: [
												AppTheme.primaryGreen.withOpacity(opacity),
												Colors.transparent,
											],
										),
									),
								),
							);
						},
					),
					_buildHolographicCard(),
				],
			),
		);
	}

	Widget _buildQuantumPanel({bool isCompact = false}) {
		final interval = isCompact
				? const Interval(0, 0.8, curve: Curves.easeOut)
				: const Interval(0, 0.6, curve: Curves.easeOut);

		final titleStyle = TextStyle(
			fontSize: isCompact ? 24 : 28,
			fontWeight: FontWeight.w700,
			color: Colors.white,
			height: 1.25,
			letterSpacing: 0.8,
		);

		final bodyStyle = TextStyle(
			fontSize: isCompact ? 15 : 16,
			color: Colors.white.withOpacity(0.82),
			height: 1.6,
		);

		return FadeTransition(
			opacity: CurvedAnimation(parent: _contentController, curve: interval),
			child: Container(
				padding: EdgeInsets.all(isCompact ? AppTheme.space32 : AppTheme.space40),
				decoration: BoxDecoration(
					borderRadius: BorderRadius.circular(AppTheme.radiusXLarge),
					border: Border.all(color: Colors.white.withOpacity(0.2), width: 1.4),
					gradient: const LinearGradient(
						begin: Alignment.topLeft,
						end: Alignment.bottomRight,
						colors: [
							Color(0x1FFFFFFF),
							Color(0x0F00B140),
						],
					),
					boxShadow: [
						BoxShadow(
							color: AppTheme.primaryGreen.withOpacity(0.18),
							blurRadius: 32,
							offset: const Offset(0, 18),
						),
					],
				),
				child: Column(
					crossAxisAlignment: isCompact ? CrossAxisAlignment.center : CrossAxisAlignment.start,
					children: [
						Row(
							mainAxisSize: MainAxisSize.min,
							children: [
								Container(
									padding: const EdgeInsets.all(AppTheme.space12),
									decoration: BoxDecoration(
										shape: BoxShape.circle,
										border: Border.all(color: Colors.white.withOpacity(0.25), width: 1.2),
										boxShadow: [
											BoxShadow(
												color: AppTheme.primaryGreen.withOpacity(0.35),
												blurRadius: 24,
											),
										],
									),
									child: Image.asset(
										'assets/images/digitalnigeria.png',
										height: isCompact ? 72 : 86,
									),
								),
								if (!isCompact) ...[
									const SizedBox(width: AppTheme.space16),
									Container(
										width: 1.5,
										height: 70,
										color: Colors.white.withOpacity(0.2),
									),
									const SizedBox(width: AppTheme.space16),
									Flexible(
										child: Text(
											'Digital Nigeria International Conference',
											style: titleStyle,
										),
									),
								],
							],
						),
						if (isCompact) ...[
							const SizedBox(height: AppTheme.space20),
							Text(
								'Digital Nigeria International Conference',
								textAlign: TextAlign.center,
								style: titleStyle,
							),
						],
						const SizedBox(height: AppTheme.space24),
						SizedBox(
							height: isCompact ? 60 : 70,
							child: AnimatedTextKit(
								repeatForever: true,
								pause: const Duration(milliseconds: 1600),
								displayFullTextOnTap: true,
								animatedTexts: [
									TyperAnimatedText(
										'Enter the quantum realm of digital transformation.',
										textStyle: bodyStyle.copyWith(fontWeight: FontWeight.w600),
										speed: const Duration(milliseconds: 60),
									),
									TyperAnimatedText(
										'Neural networks connecting Africa\'s brightest minds.',
										textStyle: bodyStyle.copyWith(fontWeight: FontWeight.w600),
										speed: const Duration(milliseconds: 60),
									),
									TyperAnimatedText(
										'Your gateway to infinite possibilities awaits.',
										textStyle: bodyStyle.copyWith(fontWeight: FontWeight.w600),
										speed: const Duration(milliseconds: 60),
									),
								],
							),
						),
						const SizedBox(height: AppTheme.space24),
						Wrap(
							spacing: AppTheme.space12,
							runSpacing: AppTheme.space12,
							alignment: isCompact ? WrapAlignment.center : WrapAlignment.start,
							children: [
								_buildQuantumChip(Icons.science_outlined, 'Quantum Computing'),
								_buildQuantumChip(Icons.memory_outlined, 'AI & Neural Networks'),
								_buildQuantumChip(Icons.public, 'Global Innovation'),
								_buildQuantumChip(Icons.workspace_premium_outlined, 'Elite Networking'),
							],
						),
						const SizedBox(height: AppTheme.space32),
						Column(
							crossAxisAlignment: isCompact ? CrossAxisAlignment.center : CrossAxisAlignment.start,
							children: [
								_buildQuantumFeature('Immerse in holographic presentations and quantum workshops.'),
								_buildQuantumFeature('Connect through AI-powered neural matchmaking.'),
								_buildQuantumFeature('Experience the future of African digital leadership.'),
							],
						),
					],
				),
			),
		);
	}

	Widget _buildHolographicCard() {
		return AnimatedBuilder(
			animation: _hologramController,
			builder: (context, child) {
				final hologramOffset = sin(_hologramController.value * 2 * pi) * 3;
				return Transform.translate(
					offset: Offset(0, hologramOffset),
					child: Container(
						constraints: const BoxConstraints(maxWidth: 520),
						decoration: BoxDecoration(
							borderRadius: BorderRadius.circular(34),
							gradient: LinearGradient(
								begin: Alignment.topLeft,
								end: Alignment.bottomRight,
								colors: [
									Colors.white.withOpacity(0.15),
									AppTheme.primaryGreen.withOpacity(0.08),
									Colors.white.withOpacity(0.05),
								],
							),
							border: Border.all(
								color: Colors.white.withOpacity(0.4 + sin(_hologramController.value * 2 * pi) * 0.1),
								width: 1.5,
							),
							boxShadow: [
								BoxShadow(
									color: AppTheme.primaryGreen.withOpacity(0.25),
									blurRadius: 40,
									offset: const Offset(0, 20),
								),
								BoxShadow(
									color: Colors.white.withOpacity(0.1),
									blurRadius: 20,
									offset: const Offset(0, -10),
								),
							],
						),
						child: ClipRRect(
							borderRadius: BorderRadius.circular(32),
							child: BackdropFilter(
								filter: ImageFilter.blur(sigmaX: 25, sigmaY: 25),
								child: Container(
									padding: const EdgeInsets.symmetric(
										horizontal: AppTheme.space32,
										vertical: AppTheme.space32,
									),
									decoration: BoxDecoration(
										borderRadius: BorderRadius.circular(32),
										color: const Color(0xB3021910),
									),
									child: Form(
										key: _formKey,
										child: Column(
											crossAxisAlignment: CrossAxisAlignment.stretch,
											mainAxisSize: MainAxisSize.min,
											children: [
												Column(
													crossAxisAlignment: CrossAxisAlignment.start,
													children: [
														Row(
															children: [
																Container(
																	width: 48,
																	height: 48,
																	decoration: BoxDecoration(
																		shape: BoxShape.circle,
																		gradient: LinearGradient(
																			colors: [
																				AppTheme.primaryGreen,
																				AppTheme.darkGreen,
																				AppTheme.primaryGreen.withOpacity(0.8),
																			],
																			begin: Alignment.topLeft,
																			end: Alignment.bottomRight,
																		),
																		boxShadow: [
																			BoxShadow(
																				color: AppTheme.primaryGreen.withOpacity(0.6),
																				blurRadius: 20,
																				offset: const Offset(0, 8),
																			),
																		],
																	),
																	child: const Icon(
																		Icons.science_outlined,
																		color: Colors.white,
																		size: 24,
																	),
																),
																const SizedBox(width: AppTheme.space16),
																Expanded(
																	child: Column(
																		crossAxisAlignment: CrossAxisAlignment.start,
																		children: const [
																			Text(
																				'Enter Quantum Realm',
																				style: TextStyle(
																					fontSize: 26,
																					fontWeight: FontWeight.w700,
																					letterSpacing: 0.4,
																					color: Colors.white,
																				),
																			),
																			SizedBox(height: 6),
																			Text(
																				'Neural networks await your digital consciousness.',
																				style: TextStyle(
																					fontSize: 14,
																					color: Color(0xCCFFFFFF),
																				),
																			),
																		],
																	),
																),
															],
														),
														const SizedBox(height: AppTheme.space24),
													],
												),
												_buildQuantumInput(
													controller: _emailController,
													label: 'Digital Identity',
													hint: 'your.neural.signature@domain.com',
													icon: Icons.psychology_outlined,
													keyboardType: TextInputType.emailAddress,
													validator: (value) {
														if (value == null || value.isEmpty) return 'Neural signature required';
														if (!value.contains('@')) return 'Enter valid quantum address';
														return null;
													},
												),
												const SizedBox(height: AppTheme.space20),
												_buildQuantumInput(
													controller: _passwordController,
													label: 'Quantum Key',
													hint: 'Enter your encryption matrix',
													icon: Icons.key_rounded,
													obscureText: _obscurePassword,
													suffixIcon: IconButton(
														onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
														icon: Icon(
															_obscurePassword ? Icons.visibility_rounded : Icons.visibility_off_rounded,
															color: Colors.white.withOpacity(0.7),
														),
													),
													validator: (value) {
														if (value == null || value.isEmpty) return 'Quantum key required';
														if (value.length < 6) return 'Key must contain at least 6 quantum bits';
														return null;
													},
												),
												const SizedBox(height: AppTheme.space16),
												Row(
													children: [
														GestureDetector(
															onTap: () => setState(() => _rememberMe = !_rememberMe),
															child: Container(
																width: 20,
																height: 20,
																decoration: BoxDecoration(
																	borderRadius: BorderRadius.circular(6),
																	border: Border.all(color: Colors.white.withOpacity(0.7), width: 1.4),
																	color: _rememberMe
																			? AppTheme.primaryGreen.withOpacity(0.85)
																			: Colors.transparent,
																),
																alignment: Alignment.center,
																child: _rememberMe
																		? const Icon(Icons.check, size: 14, color: Colors.white)
																		: null,
															),
														),
														const SizedBox(width: AppTheme.space12),
														Text(
															'Maintain quantum coherence',
															style: TextStyle(
																fontSize: 13,
																color: Colors.white.withOpacity(0.82),
																fontWeight: FontWeight.w500,
															),
														),
														const Spacer(),
														TextButton(
															onPressed: () {},
															child: const Text(
																'Quantum reset?',
																style: TextStyle(
																	color: AppTheme.accentGold,
																	fontWeight: FontWeight.w600,
																),
															),
														),
													],
												),
												const SizedBox(height: AppTheme.space24),
												SizedBox(
													height: 58,
													child: DecoratedBox(
														decoration: BoxDecoration(
															gradient: LinearGradient(
																colors: [
																	AppTheme.primaryGreen,
																	AppTheme.darkGreen,
																	AppTheme.primaryGreen.withOpacity(0.9),
																],
																begin: Alignment.topLeft,
																end: Alignment.bottomRight,
															),
															borderRadius: BorderRadius.circular(22),
															boxShadow: [
																BoxShadow(
																	color: AppTheme.primaryGreen.withOpacity(0.5),
																	blurRadius: 28,
																	offset: const Offset(0, 12),
																),
															],
														),
														child: ElevatedButton(
															onPressed: _isLoading ? null : _handleLogin,
															style: ElevatedButton.styleFrom(
																backgroundColor: Colors.transparent,
																shadowColor: Colors.transparent,
																shape: RoundedRectangleBorder(
																	borderRadius: BorderRadius.circular(22),
																),
															),
															child: _isLoading
																	? const SizedBox(
																			width: 24,
																			height: 24,
																			child: CircularProgressIndicator(
																				strokeWidth: 2.4,
																				valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
																			),
																		)
																	: const Text(
																			'Initialize Quantum Link',
																			style: TextStyle(
																				fontSize: 16,
																				fontWeight: FontWeight.bold,
																				letterSpacing: 0.8,
																				color: Colors.white,
																			),
																		),
														),
													),
												),
												const SizedBox(height: AppTheme.space24),
												Row(
													children: [
														Expanded(
															child: Divider(color: Colors.white.withOpacity(0.25)),
														),
														Padding(
															padding: const EdgeInsets.symmetric(horizontal: AppTheme.space16),
															child: Text(
																'neural bridge',
																style: TextStyle(
																	color: Colors.white.withOpacity(0.7),
																	fontWeight: FontWeight.w600,
																	letterSpacing: 0.4,
																),
															),
														),
														Expanded(
															child: Divider(color: Colors.white.withOpacity(0.25)),
														),
													],
												),
												const SizedBox(height: AppTheme.space24),
												OutlinedButton.icon(
													onPressed: _isLoading ? null : _scanQRCode,
													style: OutlinedButton.styleFrom(
														foregroundColor: Colors.white,
														side: BorderSide(color: Colors.white.withOpacity(0.55), width: 1.6),
														padding: const EdgeInsets.symmetric(vertical: AppTheme.space16),
														shape: RoundedRectangleBorder(
															borderRadius: BorderRadius.circular(18),
														),
													),
													icon: const Icon(Icons.qr_code_scanner_rounded, size: 22),
													label: const Text(
														'Scan Neural Badge',
														style: TextStyle(fontWeight: FontWeight.w600, letterSpacing: 0.4),
													),
												),
												const SizedBox(height: AppTheme.space24),
												Row(
													mainAxisAlignment: MainAxisAlignment.center,
													children: [
														Text(
															"New to the quantum network? ",
															style: TextStyle(
																color: Colors.white.withOpacity(0.78),
																fontSize: 14,
															),
														),
														GestureDetector(
															onTap: () {
																Navigator.push(
																	context,
																	MaterialPageRoute(builder: (_) => const RegisterScreenNew()),
																);
															},
															child: Container(
																padding: const EdgeInsets.symmetric(
																	horizontal: AppTheme.space12,
																	vertical: AppTheme.space8,
																),
																decoration: BoxDecoration(
																	gradient: AppTheme.goldGradient,
																	borderRadius: BorderRadius.circular(20),
																),
																child: const Text(
																	'Forge Neural Profile',
																	style: TextStyle(
																		fontWeight: FontWeight.w700,
																		color: AppTheme.darkGreen,
																		letterSpacing: 0.4,
																	),
																),
															),
														),
													],
												),
											],
										),
									),
								),
							),
						),
					),
				);
			},
		);
	}

	Widget _buildQuantumChip(IconData icon, String label) {
		return Container(
			padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
			decoration: BoxDecoration(
				borderRadius: BorderRadius.circular(22),
				color: Colors.white.withOpacity(0.12),
				border: Border.all(color: Colors.white.withOpacity(0.26)),
				boxShadow: [
					BoxShadow(
						color: AppTheme.primaryGreen.withOpacity(0.18),
						blurRadius: 18,
						offset: const Offset(0, 8),
					),
				],
			),
			child: Row(
				mainAxisSize: MainAxisSize.min,
				children: [
					Icon(icon, size: 16, color: AppTheme.accentGold),
					const SizedBox(width: 8),
					Text(
						label,
						style: const TextStyle(
							color: Colors.white,
							fontSize: 13,
							letterSpacing: 0.3,
							fontWeight: FontWeight.w600,
						),
					),
				],
			),
		);
	}

	Widget _buildQuantumFeature(String text) {
		return Padding(
			padding: const EdgeInsets.symmetric(vertical: 6),
			child: Row(
				crossAxisAlignment: CrossAxisAlignment.start,
				children: [
					const Icon(Icons.auto_awesome, size: 18, color: Color(0xFFFFC66E)),
					const SizedBox(width: AppTheme.space12),
					Expanded(
						child: Text(
							text,
							style: TextStyle(
								fontSize: 15,
								color: Colors.white.withOpacity(0.78),
								height: 1.55,
							),
						),
					),
				],
			),
		);
	}

	Widget _buildQuantumInput({
		required TextEditingController controller,
		required String label,
		required String hint,
		required IconData icon,
		bool obscureText = false,
		TextInputType? keyboardType,
		Widget? suffixIcon,
		String? Function(String?)? validator,
	}) {
		return Column(
			crossAxisAlignment: CrossAxisAlignment.start,
			children: [
				Text(
					label,
					style: const TextStyle(
						fontSize: 14,
						fontWeight: FontWeight.w600,
						letterSpacing: 0.4,
						color: Colors.white,
					),
				),
				const SizedBox(height: AppTheme.space8),
				ClipRRect(
					borderRadius: BorderRadius.circular(18),
					child: BackdropFilter(
						filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
						child: Container(
							decoration: BoxDecoration(
								color: Colors.white.withOpacity(0.15),
								borderRadius: BorderRadius.circular(18),
								border: Border.all(color: Colors.white.withOpacity(0.35), width: 1.2),
							),
							child: TextFormField(
								controller: controller,
								obscureText: obscureText,
								keyboardType: keyboardType,
								validator: validator,
								style: const TextStyle(color: Colors.white, fontSize: 16),
								decoration: InputDecoration(
									prefixIcon: Icon(icon, color: Colors.white.withOpacity(0.75), size: 22),
									hintText: hint,
									hintStyle: TextStyle(color: Colors.white.withOpacity(0.55)),
									suffixIcon: suffixIcon,
									border: InputBorder.none,
									contentPadding: const EdgeInsets.symmetric(
										horizontal: AppTheme.space16,
										vertical: AppTheme.space16,
									),
								),
							),
						),
					),
				),
			],
		);
	}
}

class _QuantumField extends StatefulWidget {
	const _QuantumField();

	@override
	State<_QuantumField> createState() => _QuantumFieldState();
}

class _QuantumFieldState extends State<_QuantumField>
		with SingleTickerProviderStateMixin {
	late final AnimationController _controller;
	late final List<_QuantumParticle> _particles;

	@override
	void initState() {
		super.initState();
		_controller = AnimationController(
			vsync: this,
			duration: const Duration(seconds: 25),
		)..repeat();

		final random = Random(2025);
		_particles = List.generate(180, (index) {
			return _QuantumParticle(
				position: Offset(random.nextDouble(), random.nextDouble()),
				size: 1.2 + random.nextDouble() * 3.8,
				speed: 0.3 + random.nextDouble() * 0.8,
				phase: random.nextDouble() * 2 * pi,
				color: index % 3 == 0
						? AppTheme.primaryGreen.withOpacity(0.6)
						: index % 3 == 1
								? const Color(0xFF00E58F).withOpacity(0.4)
								: const Color(0xFF00B6FF).withOpacity(0.3),
			);
		});
	}

	@override
	void dispose() {
		_controller.dispose();
		super.dispose();
	}

	@override
	Widget build(BuildContext context) {
		return AnimatedBuilder(
			animation: _controller,
			builder: (context, child) => CustomPaint(
				painter: _QuantumFieldPainter(_particles, _controller.value),
			),
		);
	}
}

class _QuantumParticle {
	_QuantumParticle({
		required this.position,
		required this.size,
		required this.speed,
		required this.phase,
		required this.color,
	});

	final Offset position;
	final double size;
	final double speed;
	final double phase;
	final Color color;
}

class _QuantumFieldPainter extends CustomPainter {
	_QuantumFieldPainter(this.particles, this.progress);

	final List<_QuantumParticle> particles;
	final double progress;

	@override
	void paint(Canvas canvas, Size size) {
		// Base gradient background
		final backgroundGradient = LinearGradient(
			begin: Alignment.topLeft,
			end: Alignment.bottomRight,
			colors: [
				const Color(0xFF000A05),
				const Color(0xFF001A0F),
				const Color(0xFF003020),
				AppTheme.primaryGreen.withOpacity(0.15),
			],
		);

		final backgroundPaint = Paint()..shader = backgroundGradient.createShader(Rect.fromLTWH(0, 0, size.width, size.height));
		canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), backgroundPaint);

		// Draw quantum particles
		for (final particle in particles) {
			final time = progress * 2 * pi * particle.speed + particle.phase;
			final x = particle.position.dx * size.width + sin(time) * 20;
			final y = particle.position.dy * size.height + cos(time * 0.8) * 15;

			final opacity = 0.2 + (sin(time) + 1) * 0.4;
			final currentSize = particle.size * (0.8 + (sin(time * 1.5) + 1) * 0.3);

			final paint = Paint()
				..color = particle.color.withOpacity(opacity)
				..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);

			canvas.drawCircle(Offset(x, y), currentSize, paint);
		}

		// Draw entanglement connections
		final connectionPaint = Paint()
			..color = AppTheme.primaryGreen.withOpacity(0.15)
			..strokeWidth = 1.5
			..style = PaintingStyle.stroke;

		for (int i = 0; i < particles.length; i += 8) {
			if (i + 1 < particles.length) {
				final p1 = particles[i];
				final p2 = particles[i + 1];

				final time1 = progress * 2 * pi * p1.speed + p1.phase;
				final time2 = progress * 2 * pi * p2.speed + p2.phase;

				final x1 = p1.position.dx * size.width + sin(time1) * 20;
				final y1 = p1.position.dy * size.height + cos(time1 * 0.8) * 15;
				final x2 = p2.position.dx * size.width + sin(time2) * 20;
				final y2 = p2.position.dy * size.height + cos(time2 * 0.8) * 15;

				final distance = (Offset(x1, y1) - Offset(x2, y2)).distance;
				if (distance < 120) {
					final opacity = (120 - distance) / 120 * 0.3;
					connectionPaint.color = AppTheme.primaryGreen.withOpacity(opacity);
					canvas.drawLine(Offset(x1, y1), Offset(x2, y2), connectionPaint);
				}
			}
		}
	}

	@override
	bool shouldRepaint(_QuantumFieldPainter oldDelegate) => true;
}

class _NeuralNetworkOverlay extends StatefulWidget {
	const _NeuralNetworkOverlay();

	@override
	State<_NeuralNetworkOverlay> createState() => _NeuralNetworkOverlayState();
}

class _NeuralNetworkOverlayState extends State<_NeuralNetworkOverlay>
		with SingleTickerProviderStateMixin {
	late final AnimationController _controller;
	late final List<_NeuralNode> _nodes;
	late final List<_NeuralConnection> _connections;

	@override
	void initState() {
		super.initState();
		_controller = AnimationController(
			vsync: this,
			duration: const Duration(seconds: 18),
		)..repeat();

		final random = Random(2025);
		_nodes = List.generate(24, (index) {
			return _NeuralNode(
				position: Offset(random.nextDouble(), random.nextDouble()),
				size: 3 + random.nextDouble() * 4,
				pulseSpeed: 0.4 + random.nextDouble() * 0.6,
				phase: random.nextDouble() * 2 * pi,
			);
		});

		_connections = [];
		for (int i = 0; i < _nodes.length; i++) {
			for (int j = i + 1; j < _nodes.length; j++) {
				if (random.nextDouble() < 0.15) { // 15% connection probability
					_connections.add(_NeuralConnection(
						nodeA: i,
						nodeB: j,
						strength: 0.3 + random.nextDouble() * 0.7,
						flowSpeed: 0.2 + random.nextDouble() * 0.4,
					));
				}
			}
		}
	}

	@override
	void dispose() {
		_controller.dispose();
		super.dispose();
	}

	@override
	Widget build(BuildContext context) {
		return AnimatedBuilder(
			animation: _controller,
			builder: (context, child) => CustomPaint(
				painter: _NeuralNetworkPainter(_nodes, _connections, _controller.value),
			),
		);
	}
}

class _NeuralNode {
	_NeuralNode({
		required this.position,
		required this.size,
		required this.pulseSpeed,
		required this.phase,
	});

	final Offset position;
	final double size;
	final double pulseSpeed;
	final double phase;
}

class _NeuralConnection {
	_NeuralConnection({
		required this.nodeA,
		required this.nodeB,
		required this.strength,
		required this.flowSpeed,
	});

	final int nodeA;
	final int nodeB;
	final double strength;
	final double flowSpeed;
}

class _NeuralNetworkPainter extends CustomPainter {
	_NeuralNetworkPainter(this.nodes, this.connections, this.progress);

	final List<_NeuralNode> nodes;
	final List<_NeuralConnection> connections;
	final double progress;

	@override
	void paint(Canvas canvas, Size size) {
		// Draw connections first
		for (final connection in connections) {
			final nodeA = nodes[connection.nodeA];
			final nodeB = nodes[connection.nodeB];

			final x1 = nodeA.position.dx * size.width;
			final y1 = nodeA.position.dy * size.height;
			final x2 = nodeB.position.dx * size.width;
			final y2 = nodeB.position.dy * size.height;

			// Flowing data effect
			final flowProgress = (progress * connection.flowSpeed) % 1.0;
			final flowX = x1 + (x2 - x1) * flowProgress;
			final flowY = y1 + (y2 - y1) * flowProgress;

			// Connection line
			final connectionPaint = Paint()
				..color = AppTheme.primaryGreen.withOpacity(connection.strength * 0.4)
				..strokeWidth = 1.2
				..style = PaintingStyle.stroke;

			canvas.drawLine(Offset(x1, y1), Offset(x2, y2), connectionPaint);

			// Flowing data particle
			final particlePaint = Paint()
				..color = AppTheme.accentGold.withOpacity(0.8)
				..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2);

			canvas.drawCircle(Offset(flowX, flowY), 2, particlePaint);
		}

		// Draw nodes
		for (final node in nodes) {
			final time = progress * 2 * pi * node.pulseSpeed + node.phase;
			final pulse = sin(time);
			final currentSize = node.size * (0.8 + (pulse + 1) * 0.4);

			final nodePaint = Paint()
				..color = AppTheme.primaryGreen.withOpacity(0.6 + pulse * 0.3)
				..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);

			final x = node.position.dx * size.width;
			final y = node.position.dy * size.height;

			canvas.drawCircle(Offset(x, y), currentSize, nodePaint);

			// Inner core
			final corePaint = Paint()
				..color = Colors.white.withOpacity(0.9)
				..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1);

			canvas.drawCircle(Offset(x, y), currentSize * 0.3, corePaint);
		}
	}

	@override
	bool shouldRepaint(_NeuralNetworkPainter oldDelegate) => true;
}

class _LightRays extends StatefulWidget {
	const _LightRays();

	@override
	State<_LightRays> createState() => _LightRaysState();
}

class _LightRaysState extends State<_LightRays>
		with SingleTickerProviderStateMixin {
	late final AnimationController _controller;
	late final List<_LightRay> _rays;

	@override
	void initState() {
		super.initState();
		_controller = AnimationController(
			vsync: this,
			duration: const Duration(seconds: 22),
		)..repeat();

		final random = Random(2025);
		_rays = List.generate(8, (index) {
			return _LightRay(
				angle: (index / 8) * 2 * pi,
				length: 400 + random.nextDouble() * 300,
				intensity: 0.3 + random.nextDouble() * 0.4,
				phase: random.nextDouble() * 2 * pi,
			);
		});
	}

	@override
	void dispose() {
		_controller.dispose();
		super.dispose();
	}

	@override
	Widget build(BuildContext context) {
		return AnimatedBuilder(
			animation: _controller,
			builder: (context, child) => CustomPaint(
				painter: _LightRaysPainter(_rays, _controller.value),
			),
		);
	}
}

class _LightRay {
	_LightRay({
		required this.angle,
		required this.length,
		required this.intensity,
		required this.phase,
	});

	final double angle;
	final double length;
	final double intensity;
	final double phase;
}

class _LightRaysPainter extends CustomPainter {
	_LightRaysPainter(this.rays, this.progress);

	final List<_LightRay> rays;
	final double progress;

	@override
	void paint(Canvas canvas, Size size) {
		final center = Offset(size.width / 2, size.height / 2);

		for (final ray in rays) {
			final time = progress * 2 * pi + ray.phase;
			final currentIntensity = ray.intensity * (0.7 + sin(time) * 0.3);

			final endX = center.dx + cos(ray.angle) * ray.length;
			final endY = center.dy + sin(ray.angle) * ray.length;

			final gradient = RadialGradient(
				center: Alignment.center,
				radius: ray.length / 200,
				colors: [
					AppTheme.primaryGreen.withOpacity(currentIntensity),
					AppTheme.primaryGreen.withOpacity(currentIntensity * 0.6),
					Colors.transparent,
				],
				stops: const [0.0, 0.7, 1.0],
			);

			final paint = Paint()
				..shader = gradient.createShader(Rect.fromCircle(center: center, radius: ray.length))
				..style = PaintingStyle.fill;

			// Draw ray as a triangle
			final path = Path();
			path.moveTo(center.dx, center.dy);
			path.lineTo(endX - sin(ray.angle) * 20, endY + cos(ray.angle) * 20);
			path.lineTo(endX + sin(ray.angle) * 20, endY - cos(ray.angle) * 20);
			path.close();

			canvas.drawPath(path, paint);
		}
	}

	@override
	bool shouldRepaint(_LightRaysPainter oldDelegate) => true;
}

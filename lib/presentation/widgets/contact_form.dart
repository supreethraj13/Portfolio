import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../core/theme/portfolio_tokens.dart';
import '../../domain/entities/lead_message.dart';
import '../../domain/usecases/submit_lead_use_case.dart';
import 'motion/motion_tokens.dart';
import 'portfolio_design.dart';

class ContactForm extends StatefulWidget {
  const ContactForm({required this.submitLeadUseCase, super.key});

  final SubmitLeadUseCase submitLeadUseCase;

  @override
  State<ContactForm> createState() => _ContactFormState();
}

class _ContactFormState extends State<ContactForm> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _messageController = TextEditingController();
  bool _submitting = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    setState(() {
      _submitting = true;
    });

    try {
      await widget.submitLeadUseCase.call(
        LeadMessage(
          name: _nameController.text.trim(),
          email: _emailController.text.trim(),
          message: _messageController.text.trim(),
        ),
      );
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              TweenAnimationBuilder<double>(
                tween: Tween(begin: .6, end: 1),
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : MotionTokens.hover,
                curve: MotionTokens.spring,
                builder: (context, scale, child) =>
                    Transform.scale(scale: scale, child: child),
                child: Icon(
                  Icons.check_circle_outline,
                  color: PortfolioPalette.of(context).bg,
                ),
              ),
              const SizedBox(width: PortfolioTokens.tight),
              const Expanded(
                child: Text('Message sent. Thanks for reaching out.'),
              ),
            ],
          ),
        ),
      );
      _nameController.clear();
      _emailController.clear();
      _messageController.clear();
    } on FirebaseException catch (error) {
      if (!mounted) {
        return;
      }
      final message = error.code == 'rate-limit-exceeded'
          ? 'Rate limit reached. Please wait before sending another message.'
          : error.code == 'permission-denied'
          ? 'Submission blocked by Firestore rules or rate limits. Wait and try again.'
          : 'Failed to send message: ${error.message ?? error.code}';
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed to send message: $error')));
    } finally {
      if (mounted) {
        setState(() {
          _submitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final palette = PortfolioPalette.of(context);
    final body = PortfolioTokens.body(width).copyWith(color: palette.body);
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            headingLevel: 3,
            child: Text(
              'Send a Message',
              style: PortfolioTokens.smallHeading(
                width,
              ).copyWith(color: palette.ink, fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(height: PortfolioTokens.tight),
          Text('Share your requirement, idea, or role details.', style: body),
          const SizedBox(height: PortfolioTokens.related),
          TextFormField(
            controller: _nameController,
            maxLength: 80,
            decoration: const InputDecoration(
              floatingLabelBehavior: FloatingLabelBehavior.auto,
              labelText: 'Name',
            ),
            validator: (value) {
              final text = value?.trim() ?? '';
              if (text.isEmpty) {
                return 'Please enter your name';
              }
              if (text.length < 2) {
                return 'Name must be at least 2 characters';
              }
              return null;
            },
          ),
          const SizedBox(height: PortfolioTokens.related),
          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(
              floatingLabelBehavior: FloatingLabelBehavior.auto,
              labelText: 'Email',
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Please enter your email';
              }
              final emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
              return emailPattern.hasMatch(value.trim())
                  ? null
                  : 'Enter a valid email';
            },
          ),
          const SizedBox(height: PortfolioTokens.related),
          TextFormField(
            controller: _messageController,
            maxLength: 2000,
            maxLines: 4,
            decoration: const InputDecoration(
              floatingLabelBehavior: FloatingLabelBehavior.auto,
              labelText: 'Message',
              alignLabelWithHint: true,
            ),
            validator: (value) {
              final text = value?.trim() ?? '';
              if (text.isEmpty) {
                return 'Please enter a message';
              }
              if (text.length < 5) {
                return 'Message must be at least 5 characters';
              }
              return null;
            },
          ),
          const SizedBox(height: PortfolioTokens.related),
          PortfolioButton(
            label: _submitting ? 'Sending…' : 'Send Message',
            onPressed: _submitting ? null : _submit,
          ),
        ],
      ),
    );
  }
}

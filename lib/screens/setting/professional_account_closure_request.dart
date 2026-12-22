import 'package:doctro/constant/color_constant.dart';
import 'package:doctro/localization/localization_constant.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens the existing public request process, not the Patient-only erase API.
/// No account credentials, tokens, identity documents or health data are passed.
class ProfessionalAccountClosureRequestTile extends StatefulWidget {
  const ProfessionalAccountClosureRequestTile({super.key, this.openLink});

  final Future<bool> Function(Uri)? openLink;

  static final requestPage =
      Uri.https('medic.care360hms.com', '/account-deletion.html');

  @override
  State<ProfessionalAccountClosureRequestTile> createState() =>
      _ProfessionalAccountClosureRequestTileState();
}

class _ProfessionalAccountClosureRequestTileState
    extends State<ProfessionalAccountClosureRequestTile> {
  bool _opening = false;

  Future<void> _openRequestPage() async {
    if (_opening) return;
    setState(() => _opening = true);
    var opened = false;
    try {
      final url = ProfessionalAccountClosureRequestTile.requestPage;
      opened = await (widget.openLink?.call(url) ??
          launchUrl(url, mode: LaunchMode.externalApplication));
    } catch (_) {
      // Browser failures are reported without raw exception details.
    }
    if (!mounted) return;
    setState(() => _opening = false);
    if (!opened) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: SelectableText(
          '${localizedOr(context, 'plus_account_deletion_link_error', 'Could not open the request page. Visit this address in your browser:')}\n'
          '${ProfessionalAccountClosureRequestTile.requestPage}',
        ),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1,
      shadowColor: black.withValues(alpha: 0.08),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Semantics(
        link: true,
        child: ListTile(
          key: const Key('plus-account-deletion-link'),
          onTap: _opening ? null : _openRequestPage,
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          leading: Container(
            height: 40,
            width: 40,
            decoration: BoxDecoration(
              color: loginButton.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.delete_outline_rounded, color: hintColor, size: 20),
          ),
          title: Text(
            localizedOr(context, 'plus_account_deletion_request', 'Request account deletion'),
            style: TextStyle(color: hintColor, fontSize: 15, fontWeight: FontWeight.w600),
          ),
          subtitle: Text(localizedOr(
            context,
            'plus_account_deletion_request_detail',
            'Open the official Care360 request page. Staff verify account ownership and review applicable retention requirements. Opening this page does not submit a request or delete your account.',
          )),
          trailing: Icon(Icons.open_in_new, color: passwordVisibility),
        ),
      ),
    );
  }
}

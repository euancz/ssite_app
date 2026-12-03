part of '../main_screen.dart';

class _DocumentTile extends StatelessWidget {
  const _DocumentTile({required this.post});
  final CmsPost post;
  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 16),
    clipBehavior: Clip.antiAlias,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InkWell(
          onTap: () => _openPost(context, post),
          child: SizedBox(height: 216, child: _DocumentPreview(post: post)),
        ),
        Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: const Color(0xFFB9EDFC),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  child: Text(
                    post.category?.isNotEmpty == true
                        ? post.category!
                        : 'Uncategorized',
                    style: const TextStyle(fontSize: 10),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                post.title,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  height: 1.2,
                  letterSpacing: -.6,
                ),
              ),
              const SizedBox(height: 12),
              if (post.academicYear?.isNotEmpty == true)
                Text('Academic year: ${post.academicYear}'),
              if (post.semester?.isNotEmpty == true)
                Text('Semester ${post.semester}'),
              if (post.createdAt != null) Text(formatCmsDate(post.createdAt)),
              Wrap(
                spacing: 8,
                children: [
                  TextButton(
                    onPressed: () => _openPost(context, post),
                    child: const Text('View details'),
                  ),
                  if (post.fileUrl != null)
                    TextButton.icon(
                      onPressed: () => _openPdf(context, post),
                      icon: const Icon(Icons.picture_as_pdf_outlined, size: 18),
                      label: const Text('View PDF'),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _DocumentPreview extends StatelessWidget {
  const _DocumentPreview({required this.post});
  final CmsPost post;

  @override
  Widget build(BuildContext context) {
    final fallback = ColoredBox(
      color: const Color(0xFFEAF7FB),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(
            'assets/images/ssite_logo_cropped.png',
            width: 60,
            height: 60,
          ),
          const SizedBox(height: 12),
          const Text('SSITE Official Document'),
          const SizedBox(height: 8),
          const Text(
            'Open document for details',
            style: TextStyle(fontSize: 12, color: muted),
          ),
        ],
      ),
    );
    final url = post.fileUrl;
    if (url == null || CmsApi.instance.bearer == null) return fallback;
    return PdfDocumentViewBuilder.uri(
      Uri.parse(url),
      headers: CmsApi.instance.headersForUrl(url),
      preferRangeAccess: true,
      loadingBuilder: (_) => fallback,
      errorBuilder: (_, _, _) => fallback,
      builder: (_, document) => document == null || document.pages.isEmpty
          ? fallback
          : PdfPageView(
              document: document,
              pageNumber: 1,
              maximumDpi: 96,
              alignment: Alignment.topCenter,
            ),
    );
  }
}

class _TransactionTable extends StatelessWidget {
  const _TransactionTable({required this.posts, this.filtered = false});
  final List<CmsPost> posts;
  final bool filtered;
  @override
  Widget build(BuildContext context) {
    Widget cell(String text, {bool heading = false}) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
      child: Text(
        text,
        style: TextStyle(
          fontSize: heading ? 10 : 13,
          color: heading ? muted : ink,
          fontWeight: heading ? FontWeight.w700 : FontWeight.w400,
        ),
      ),
    );
    return _Surface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Heading(
            context.copy('transparency', 'register_heading', 'Transactions'),
          ),
          Table(
            defaultVerticalAlignment: TableCellVerticalAlignment.middle,
            columnWidths: const {
              0: FlexColumnWidth(54),
              1: FlexColumnWidth(27),
              2: FlexColumnWidth(19),
            },
            border: const TableBorder(
              horizontalInside: BorderSide(color: line),
            ),
            children: [
              TableRow(
                decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(color: Color(0xFFAAB9C2))),
                ),
                children: [
                  for (final title in ['Event title', 'Date', 'Amount'])
                    cell(title.toUpperCase(), heading: true),
                ],
              ),
              for (final post in posts)
                TableRow(
                  children: [
                    TextButton(
                      style: TextButton.styleFrom(
                        alignment: Alignment.centerLeft,
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        minimumSize: const Size(0, 44),
                      ),
                      onPressed: () => _openPost(context, post),
                      child: Text(post.title),
                    ),
                    cell(
                      post.date == null
                          ? 'Date unavailable'
                          : formatCmsDate(post.date),
                    ),
                    cell('PHP ${post.amount ?? '\u2014'}'),
                  ],
                ),
            ],
          ),
          if (posts.isEmpty)
            _Empty(
              filtered
                  ? 'No matching transactions. Try another search or report year.'
                  : 'No published transactions yet. Check back soon for the latest records.',
            ),
        ],
      ),
    );
  }
}

void _openPdf(BuildContext context, CmsPost post) {
  if (post.fileUrl == null) return;
  if (CmsApi.instance.bearer != null && post.viewCount != null) {
    unawaited(
      CmsApi.instance
          .sendAction('engagement/${post.module}/${post.id}/view', {})
          .then<void>((_) {}, onError: (Object _) {}),
    );
  }
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => Scaffold(
        appBar: AppBar(title: Text(post.title)),
        body: PdfViewer.uri(
          Uri.parse(post.fileUrl!),
          headers: CmsApi.instance.headersForUrl(post.fileUrl!),
        ),
      ),
    ),
  );
}

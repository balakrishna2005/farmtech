import 'package:flutter/material.dart';
import 'search_data.dart';

class SearchResultsPage extends StatefulWidget {
  final String searchQuery;

  const SearchResultsPage({Key? key, required this.searchQuery})
    : super(key: key);

  @override
  _SearchResultsPageState createState() => _SearchResultsPageState();
}

class _SearchResultsPageState extends State<SearchResultsPage> {
  late List<SearchItem> filteredResults;

  @override
  void initState() {
    super.initState();
    _filterResults(widget.searchQuery);
  }

  void _filterResults(String query) {
    setState(() {
      filteredResults = farmTechData
          .where(
            (item) =>
                item.title.toLowerCase().contains(query.toLowerCase()) ||
                item.description.toLowerCase().contains(query.toLowerCase()) ||
                item.category.toLowerCase().contains(query.toLowerCase()),
          )
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Search Results'),
        backgroundColor: Colors.green,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search again...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onChanged: _filterResults,
            ),
          ),
          Expanded(
            child: filteredResults.isEmpty
                ? Center(
                    child: Text(
                      'No results found for "${widget.searchQuery}"',
                      style: TextStyle(fontSize: 16, color: Colors.grey),
                      textAlign: TextAlign.center,
                    ),
                  )
                : ListView.builder(
                    itemCount: filteredResults.length,
                    itemBuilder: (context, index) {
                      final item = filteredResults[index];
                      return Card(
                        margin: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        child: ListTile(
                          leading: Icon(Icons.search, color: Colors.green),
                          title: Text(item.title),
                          subtitle: Text(
                            '${item.category} • ${item.description}',
                          ),
                          onTap: () {
                            Navigator.pushNamed(context, item.route);
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

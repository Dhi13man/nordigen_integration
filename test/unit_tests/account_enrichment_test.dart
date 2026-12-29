import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nordigen_integration/nordigen_integration.dart';
import 'package:test/test.dart';

const Map<String, String> _amount = <String, String>{
  'amount': '1.00',
  'currency': 'EUR',
};

// Synthetic extension keys exercise preservation without assuming a taxonomy.
const Map<String, dynamic> _extra = <String, dynamic>{
  'sampleCategory': <String, String>{'label': 'Food'},
  'sampleInsights': <dynamic>[true, null, 2],
  'sampleOptional': null,
};

NordigenAccountInfoAPI _api(
  String resource,
  Map<String, dynamic> body, {
  int status = 200,
}) => NordigenAccountInfoAPI(
  accessToken: 'mock',
  client: MockClient((http.Request request) async {
    expect(request.method, 'GET');
    expect(
      request.url,
      Uri.https(
        'bankaccountdata.gocardless.com',
        '/api/v2/accounts/mock/$resource/',
      ),
    );
    expect(request.headers['Authorization'], 'Bearer mock');
    expect(request.body, isEmpty);
    return http.Response(jsonEncode(body), status);
  }),
);

void main() {
  test('booked transactions retain extra data and entry references', () async {
    final NordigenAccountInfoAPI api = _api('transactions', <String, dynamic>{
      'transactions': <String, dynamic>{
        'booked': <dynamic>[
          <String, dynamic>{
            'transactionAmount': _amount,
            'entryReference': 'sample',
            ..._extra,
          },
        ],
      },
    });
    final Map<String, List<TransactionData>> result = await api
        .getAccountTransactions(accountID: 'mock');
    expect(result['pending'], isEmpty);
    final TransactionData item = result['booked']!.single;
    expect(item.toMap()['entryReference'], 'sample');
    expect(item.toMap()['transactionAmount'], _amount);
    expect(item.additionalFields, _extra);
    expect(item.toString(), isNot(contains('sampleCategory')));
    for (final String key in _extra.keys) {
      expect(item.toMap(), isNot(contains(key)));
      expect(item.toEnrichedMap(), containsPair(key, _extra[key]));
    }
  });

  test('account details retain nested extra data', () async {
    final NordigenAccountInfoAPI api = _api('details', <String, dynamic>{
      'account': <String, dynamic>{'currency': 'EUR', ..._extra},
    });
    final AccountDetails item = await api.getAccountDetails(accountID: 'mock');
    expect(item.currency, 'EUR');
    expect(item.additionalFields, _extra);
    expect(item.toString(), isNot(contains('sampleCategory')));
    for (final String key in _extra.keys) {
      expect(item.toMap(), isNot(contains(key)));
      expect(item.toEnrichedMap(), containsPair(key, _extra[key]));
    }
  });

  test('missing enrichment and booked items keep the standard shape', () async {
    final NordigenAccountInfoAPI api = _api('transactions', <String, dynamic>{
      'transactions': <String, dynamic>{
        'pending': <dynamic>[
          <String, dynamic>{'transactionAmount': _amount},
        ],
      },
    });
    final Map<String, List<TransactionData>> result = await api
        .getAccountTransactions(accountID: 'mock');
    expect(result['booked'], isEmpty);
    expect(
      result['pending']!.single.toMap(),
      const TransactionData(
        transactionAmount: AmountData(amount: '1.00', currency: 'EUR'),
      ).toMap(),
    );
  });

  test('typed values take precedence in enriched JSON', () {
    const AccountDetails details = AccountDetails(
      currency: 'EUR',
      additionalFields: <String, dynamic>{'currency': 'USD', ..._extra},
    );
    final AccountDetails restored = AccountDetails.fromMap(
      jsonDecode(jsonEncode(details.toEnrichedMap())),
    );
    expect(restored.currency, 'EUR');
    expect(restored.additionalFields, _extra);
  });

  test('access errors preserve status, detail and URI', () async {
    final NordigenAccountInfoAPI api = _api('transactions', <String, dynamic>{
      'detail': 'Unavailable',
    }, status: 403);
    await expectLater(
      api.getAccountTransactions(accountID: 'mock'),
      throwsA(
        isA<http.ClientException>()
            .having(
              (http.ClientException e) => e.message,
              'message',
              'Error Code: 403, Reason: Unavailable',
            )
            .having(
              (http.ClientException e) => e.uri?.path,
              'path',
              '/api/v2/accounts/mock/transactions/',
            ),
      ),
    );
  });
}

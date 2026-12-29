part of 'package:nordigen_integration/nordigen_integration.dart';

/// Transaction Data Model for Nordigen.
///
/// The only mandatory value is [transactionAmount].
///
/// Refer https://nordigen.com/en/docs/account-information/output/transactions/.
/// for all the optional and conditional (nullable) values.
class TransactionData {
  const TransactionData({
    this.id,
    this.endToEndId,
    this.entryReference,
    this.mandateId,
    this.checkId,
    this.creditorId,
    this.bookingDate,
    this.valueDate,
    required this.transactionAmount,
    this.currencyExchange,
    this.creditorName,
    this.creditorAccount,
    this.creditorAgent,
    this.ultimateCreditor,
    this.debtorName,
    this.debtorAccount,
    this.debtorAgent,
    this.ultimateDebtor,
    this.remittanceInformationUnstructured,
    this.remittanceInformationUnstructuredArray,
    this.remittanceInformationStructured,
    this.remittanceInformationStructuredArray,
    this.additionalInformation,
    this.additionalInformationStructured,
    this.purposeCode,
    this.bankTransactionCode,
    this.proprietaryBankTransactionCode,
    this.balanceAfterTransaction,
    this.links,
    this.additionalFields = const <String, dynamic>{},
  });

  /// For easy Data Model Generation from Map fetched by querying Nordigen.
  ///
  /// Value in the [fetchedMap] for 'transactionAmount' key, corresponding to
  /// [transactionAmount] field, is required as per API docs.
  factory TransactionData.fromMap(dynamic fetchedMap) => TransactionData(
    id: fetchedMap['transactionId'] as String?,
    endToEndId: fetchedMap['endToEndId'] as String?,
    entryReference: fetchedMap['entryReference'] as String?,
    mandateId: fetchedMap['mandateId'] as String?,
    checkId: fetchedMap['checkId'] as String?,
    creditorId: fetchedMap['creditorId'] as String?,
    bookingDate: fetchedMap['bookingDate'] as String?,
    valueDate: fetchedMap['valueDate'] as String?,
    transactionAmount: AmountData.fromMap(fetchedMap['transactionAmount']!),
    currencyExchange: (fetchedMap['currencyExchange'] as List<dynamic>?)
        ?.map(
          (dynamic e) => Map<String, dynamic>.from(e as Map<dynamic, dynamic>),
        )
        .toList(),
    creditorName: fetchedMap['creditorName'] as String?,
    creditorAccount: fetchedMap['creditorAccount'] as Map<String, dynamic>?,
    creditorAgent: fetchedMap['creditorAgent'] as String?,
    ultimateCreditor: fetchedMap['ultimateCreditor'] as String?,
    debtorName: fetchedMap['debtorName'] as String?,
    debtorAccount: fetchedMap['debtorAccount'] as Map<String, dynamic>?,
    debtorAgent: fetchedMap['debtorAgent'] as String?,
    ultimateDebtor: fetchedMap['ultimateDebtor'] as String?,
    remittanceInformationUnstructured:
        fetchedMap['remittanceInformationUnstructured'] as String?,
    remittanceInformationUnstructuredArray:
        (fetchedMap['remittanceInformationUnstructuredArray'] as List<dynamic>?)
            ?.map<String>((dynamic item) => item as String)
            .toList(),
    remittanceInformationStructured:
        fetchedMap['remittanceInformationStructured'] as String?,
    remittanceInformationStructuredArray:
        fetchedMap['remittanceInformationStructuredArray'] as List<dynamic>?,
    additionalInformation: fetchedMap['additionalInformation'] as String?,
    additionalInformationStructured:
        fetchedMap['additionalInformationStructured'] as dynamic,
    purposeCode: fetchedMap['purposeCode'] as String?,
    bankTransactionCode: fetchedMap['bankTransactionCode'] as String?,
    proprietaryBankTransactionCode:
        fetchedMap['proprietaryBankTransactionCode'] as String?,
    // Verify key of balanceAfterTransaction from
    // https://nordigen.com/en/docs/account-information/output/transactions/
    balanceAfterTransaction: fetchedMap['balanceAfterTransaction'] != null
        ? Balance.fromMap(fetchedMap['balanceAfterTransaction'])
        : null,
    links: fetchedMap['_links'] as List<String>?,
    additionalFields: _additionalFields(fetchedMap, _standardKeys),
  );

  /// Extra response fields, including any provider-specific enrichment.
  final Map<String, dynamic> additionalFields;

  // Derive the keys once from the serializer so typed fields take precedence.
  static final Set<String> _standardKeys = const TransactionData(
    transactionAmount: AmountData(amount: '', currency: ''),
  ).toMap().keys.toSet();

  /// Includes [additionalFields] without overriding typed fields.
  Map<String, dynamic> toEnrichedMap() => <String, dynamic>{
    ...additionalFields,
    ...toMap(),
  };

  /// Serializes only standard fields for compatibility.
  Map<String, dynamic> toMap() => <String, dynamic>{
    'transactionId': id,
    'endToEndId': endToEndId,
    'entryReference': entryReference,
    'mandateId': mandateId,
    'checkId': checkId,
    'creditorId': creditorId,
    'bookingDate': bookingDate,
    'valueDate': valueDate,
    'transactionAmount': transactionAmount.toMap(),
    'currencyExchange': currencyExchange,
    'creditorName': creditorName,
    'creditorAccount': creditorAccount,
    'creditorAgent': creditorAgent,
    'ultimateCreditor': ultimateCreditor,
    'debtorName': debtorName,
    'debtorAccount': debtorAccount,
    'debtorAgent': debtorAgent,
    'ultimateDebtor': ultimateDebtor,
    'remittanceInformationUnstructured': remittanceInformationUnstructured,
    'remittanceInformationUnstructuredArray':
        remittanceInformationUnstructuredArray,
    'remittanceInformationStructured': remittanceInformationStructured,
    'remittanceInformationStructuredArray':
        remittanceInformationStructuredArray,
    'additionalInformation': additionalInformation,
    'additionalInformationStructured': additionalInformationStructured,
    'purposeCode': purposeCode,
    'bankTransactionCode': bankTransactionCode,
    'proprietaryBankTransactionCode': proprietaryBankTransactionCode,
    'balanceAfterTransaction': balanceAfterTransaction?.toMap(),
    '_links': links,
  };

  /// Identifier of this particular Transaction
  final String? id;

  /// Unique end to end ID
  final String? endToEndId;

  /// Identification of the transaction as used for reference
  /// given by Institution.
  final String? entryReference;

  /// Identification of Mandates, e.g. a SEPA Mandate ID
  final String? mandateId;

  /// Identification of a Cheque.
  final String? checkId;

  /// 	Identification of Creditors, e.g. a SEPA Creditor ID
  final String? creditorId;

  /// Date when an entry is posted to an account on Institution's books
  /// as [String].
  final String? bookingDate;

  /// Date at which assets become available to the account owner in case of a
  /// credit. As [String].
  final String? valueDate;

  /// Transaction amount details associated with this.
  final AmountData transactionAmount;

  /// Map of Report Exchange Rate.
  final List<Map<String, dynamic>>? currencyExchange;

  /// Name of the Transaction creditor if a "Debited" transaction
  final String? creditorName;

  /// Creditor Account Map (if any)
  final Map<String, dynamic>? creditorAccount;

  /// BICFI of the Transaction creditor (if any)
  final String? creditorAgent;

  /// Transaction's ultimate creditor (if any)
  final String? ultimateCreditor;

  /// Name of the debtor if a "Credited" transaction
  final String? debtorName;

  /// Debtor Account Map (if any)
  final Map<String, dynamic>? debtorAccount;

  /// BICFI of the Transaction debtor (if any)
  final String? debtorAgent;

  /// Transaction's ultimate debtor (if any)
  final String? ultimateDebtor;

  /// Unstructured Remittance information about the Transaction (if any)
  final String? remittanceInformationUnstructured;

  /// Unstructured Remittance information Array about the Transaction (if any)
  final List<String>? remittanceInformationUnstructuredArray;

  /// Structured Remittance information about the Transaction (if any)
  final String? remittanceInformationStructured;

  /// Structured Remittance information Array about the Transaction (if any)
  final List<dynamic>? remittanceInformationStructuredArray;

  /// Might be used by the Institution to transport additional transaction
  /// information.
  final String? additionalInformation;

  /// Is used if and only if the bookingStatus entry equals "information"
  final dynamic additionalInformationStructured;

  /// The transaction's purpose code (if any)
  final String? purposeCode;

  /// Bank transaction code as used by the Institution and using the
  /// sub elements of this structured code defined by ISO20022.
  final String? bankTransactionCode;

  /// Proprietary bank transaction code as used within community/within an
  /// Institution.
  final String? proprietaryBankTransactionCode;

  ///	This is the balance after this transaction.
  /// Recommended balance type is interimBooked.
  final Balance? balanceAfterTransaction;

  /// The following links could be used here: transactionDetails for retrieving
  /// details of a transaction.
  final List<String>? links;

  /// Excludes provider-specific fields from implicit string conversion.
  @override
  String toString() => jsonEncode(toMap());
}

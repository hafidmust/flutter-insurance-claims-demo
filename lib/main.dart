import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'bloc/claims_bloc.dart';
import 'screens/claims_list_screen.dart';
import 'services/claim_service.dart';

void main() {
  runApp(const InsuranceClaimsApp());
}

class InsuranceClaimsApp extends StatelessWidget {
  const InsuranceClaimsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Insurance Claims',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: BlocProvider(
        create: (context) => ClaimsBloc(
          claimService: ClaimService(),
        ),
        child: const ClaimsListScreen(),
      ),
      debugShowCheckedModeBanner: false,
    );
  }
}

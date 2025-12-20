// lib/services/deepseek_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;

class DeepSeekService {
  static const String _baseUrl = 'https://api.deepseek.com';
  static const String _apiKey = 'sk-8d3a768b1cde4932a711fe91008d88e9';

  static Future<Map<String, dynamic>> analyzeSymptomsWithResources({
    required Map<String, bool> symptoms,
    required String location,
    required String age,
    required String gender,
  }) async {
    try {
      final selectedSymptoms = symptoms.entries
          .where((entry) => entry.value)
          .map((entry) => entry.key)
          .toList();

      final prompt = """
MEDICAL SYMPTOM ANALYSIS - GENERATE DYNAMIC CONTENT ONLY

CRITICAL INSTRUCTIONS:
- Generate ALL content FRESHLY based ONLY on these specific symptoms: ${selectedSymptoms.join(', ')}
- DO NOT use any pre-written templates, generic home remedies, or standard medication lists
- Create EVERYTHING dynamically tailored to this exact case
- Focus on waterborne diseases but consider all possibilities
- Ensure content is appropriate for location: $location

PATIENT CONTEXT:
- Age: $age
- Gender: $gender  
- Location: $location
- Active Symptoms: ${selectedSymptoms.join(', ')}

REQUIRED JSON RESPONSE STRUCTURE:
{
  "risk_level": "HIGH/MEDIUM/LOW",
  "analysis_summary": "Detailed dynamic analysis based on current symptoms",
  "recommendations": ["Specific action items generated for this case"],
  "recommended_medicines": [{"name": "", "hindi_name": "", "purpose": "", "usage": "", "hindi_usage": "", "type": ""}],
  "home_remedies": [{"name": "", "hindi_name": "", "benefits": "", "preparation": "", "hindi_preparation": ""}],
  "emergency_indicators": ["Warning signs specific to these symptoms"],
  "preventive_measures": ["Preventive actions for this specific case"],
  "potential_conditions": ["Possible conditions based on symptom combination"]
}

Generate ALL content dynamically. No pre-inserted remedies or medications.
""";

      final response = await http.post(
        Uri.parse('$_baseUrl/chat/completions'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_apiKey',
        },
        body: jsonEncode({
          'model': 'deepseek-chat',
          'messages': [
            {
              'role': 'system',
              'content': '''You are a medical AI assistant that generates FRESH, DYNAMIC content. 
              NEVER use pre-written templates, standard home remedies, or generic medication lists.
              Create ALL analysis, recommendations, medicines, and remedies SPECIFICALLY for each unique case.
              Base everything solely on the provided symptoms and patient context.
              Respond in valid JSON format only.'''
            },
            {'role': 'user', 'content': prompt}
          ],
          'temperature': 0.7,
          'max_tokens': 4000,
          'response_format': { 'type': 'json_object' }
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final content = data['choices'][0]['message']['content'];

        // Parse the JSON response
        try {
          final jsonResponse = jsonDecode(content);

          // Validate that we have the required structure
          if (_isValidResponse(jsonResponse)) {
            return {
              ...jsonResponse,
              'is_dynamic': true,
              'generated_at': DateTime.now().toIso8601String(),
              'symptoms_analyzed': selectedSymptoms,
            };
          } else {
            throw Exception('Invalid response structure from AI');
          }
        } catch (e) {
          return _getMinimalFallback(selectedSymptoms, age, gender, location);
        }
      } else {
        throw Exception('API error: ${response.statusCode}');
      }
    } catch (e) {
      return _getMinimalFallback(
          symptoms.entries.where((entry) => entry.value).map((entry) => entry.key).toList(),
          age,
          gender,
          location
      );
    }
  }

  static bool _isValidResponse(Map<String, dynamic> response) {
    return response.containsKey('risk_level') &&
        response.containsKey('analysis_summary') &&
        response.containsKey('recommendations');
  }

  static Map<String, dynamic> _getMinimalFallback(
      List<String> selectedSymptoms, String age, String gender, String location) {

    final symptomCount = selectedSymptoms.length;
    final riskLevel = symptomCount >= 3 ? 'HIGH' : symptomCount >= 1 ? 'MEDIUM' : 'LOW';

    return {
      'risk_level': riskLevel,
      'analysis_summary': 'AI analysis temporarily unavailable. Based on $symptomCount symptoms reported. Please consult healthcare professional for accurate diagnosis.',
      'recommendations': [
        'Consult with a qualified healthcare provider immediately',
        'Monitor your symptoms closely and maintain hydration',
        'Avoid self-medication without professional medical advice',
        'Seek emergency care if symptoms worsen significantly',
        'Keep a record of symptom progression and severity'
      ],
      'recommended_medicines': [],
      'home_remedies': [],
      'emergency_indicators': [
        'High fever (above 102°F/39°C)',
        'Severe dehydration symptoms',
        'Difficulty breathing',
        'Persistent vomiting preventing fluid intake',
        'Significant change in mental state'
      ],
      'preventive_measures': [
        'Practice good hand hygiene with soap and water',
        'Ensure safe drinking water sources',
        'Maintain clean food preparation practices',
        'Follow local health authority guidelines'
      ],
      'potential_conditions': ['Consult healthcare professional for diagnosis'],
      'is_fallback': true,
      'generated_at': DateTime.now().toIso8601String(),
    };
  }

  static Future generateDynamicAnalysis({required List<String> symptoms, required String location, required String age, required String gender, String?  patientName}) async {}
}
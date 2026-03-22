import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../controller/bloc/order_bloc.dart';
import '../../controller/bloc/order_event.dart';
import '../../controller/bloc/order_state.dart';

class AddOrderScreen extends StatefulWidget {
  const AddOrderScreen({super.key});

  @override
  State<AddOrderScreen> createState() => _AddOrderScreenState();
}

class _AddOrderScreenState extends State<AddOrderScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _itemsController = TextEditingController();
  final _priceController = TextEditingController();

  String? _selectedService;
  double _totalPrice = 0.0;

  final List<String> _services = [
    'Washing',
    'Dry Cleaning',
    'Ironing',
    'Washing & Ironing',
  ];

  void _calculateTotal() {
    final items = int.tryParse(_itemsController.text) ?? 0;
    final price = double.tryParse(_priceController.text) ?? 0.0;
    setState(() => _totalPrice = items * price);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _itemsController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double sw = MediaQuery.of(context).size.width;
    final double sh = MediaQuery.of(context).size.height;

    return BlocListener<OrderBloc, OrderState>(
      listener: (context, state) {
        if (state is OrdersLoaded) {
          // بعد الإضافة بنجاح ارجع للقائمة
          Navigator.pop(context);
        }
        if (state is OrderError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: Colors.red,
            ),
          );
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF0F0F5),
        appBar: AppBar(
          backgroundColor: const Color(0xFFD32F2F),
          title: Text(
            'New Order',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: sw * 0.05,
            ),
          ),
          centerTitle: true,
          iconTheme: const IconThemeData(color: Colors.white),
          toolbarHeight: sh * 0.07,
        ),
        body: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: sw * 0.04,
            vertical: sh * 0.025,
          ),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                // Customer Name
                _buildLabel('Customer Name', sw),
                _buildTextField(
                  controller: _nameController,
                  hint: 'Enter customer name',
                  sw: sw,
                  sh: sh,
                  keyboardType: TextInputType.name,
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return 'Customer name is required';
                    }
                    if (val.trim().length < 3) {
                      return 'Name must be at least 3 characters';
                    }
                    return null;
                  },
                ),
                SizedBox(height: sh * 0.02),

                // Phone Number
                _buildLabel('Phone Number', sw),
                _buildTextField(
                  controller: _phoneController,
                  hint: 'e.g. 51234567',
                  sw: sw,
                  sh: sh,
                  keyboardType: TextInputType.phone,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  validator: (val) {
                    if (val == null || val.trim().isEmpty) {
                      return 'Phone number is required';
                    }
                    if (val.length < 8) {
                      return 'Enter a valid phone number';
                    }
                    return null;
                  },
                ),
                SizedBox(height: sh * 0.02),

                // Service Type Dropdown
                _buildLabel('Service Type', sw),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(sw * 0.03),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: DropdownButtonFormField<String>(
                    initialValue: _selectedService,
                    hint: Text(
                      'Select service type',
                      style: TextStyle(
                          color: Colors.grey, fontSize: sw * 0.037),
                    ),
                    decoration: InputDecoration(
                      contentPadding: EdgeInsets.symmetric(
                          horizontal: sw * 0.04, vertical: sh * 0.018),
                      border: InputBorder.none,
                    ),
                    items: _services.map((service) {
                      return DropdownMenuItem(
                        value: service,
                        child: Text(
                          service,
                          style: TextStyle(fontSize: sw * 0.037),
                        ),
                      );
                    }).toList(),
                    onChanged: (val) =>
                        setState(() => _selectedService = val),
                    validator: (val) =>
                    val == null ? 'Please select a service type' : null,
                  ),
                ),
                SizedBox(height: sh * 0.02),

                // Number of Items + Price per Item (جنب بعض)
                Row(
                  children: [
                    // Number of Items
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLabel('No. of Items', sw),
                          _buildTextField(
                            controller: _itemsController,
                            hint: '0',
                            sw: sw,
                            sh: sh,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly
                            ],
                            onChanged: (_) => _calculateTotal(),
                            validator: (val) {
                              if (val == null || val.trim().isEmpty) {
                                return 'Required';
                              }
                              if (int.tryParse(val) == null ||
                                  int.parse(val) <= 0) {
                                return 'Must be > 0';
                              }
                              return null;
                            },
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: sw * 0.04),
                    // Price per Item
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLabel('Price / Item (\$)', sw),
                          _buildTextField(
                            controller: _priceController,
                            hint: '0.00',
                            sw: sw,
                            sh: sh,
                            keyboardType:
                            const TextInputType.numberWithOptions(
                                decimal: true),
                            onChanged: (_) => _calculateTotal(),
                            validator: (val) {
                              if (val == null || val.trim().isEmpty) {
                                return 'Required';
                              }
                              if (double.tryParse(val) == null ||
                                  double.parse(val) <= 0) {
                                return 'Must be > 0';
                              }
                              return null;
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: sh * 0.025),

                // Total Price (محسوب تلقائياً)
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(
                    horizontal: sw * 0.05,
                    vertical: sh * 0.02,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFD32F2F).withRed(1),
                    borderRadius: BorderRadius.circular(sw * 0.03),
                    border: Border.all(
                        color: const Color(0xFFD32F2F).withRed(1)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Total Price',
                        style: TextStyle(
                          fontSize: sw * 0.04,
                          color: Colors.black87,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        '\$${_totalPrice.toStringAsFixed(2)}',
                        style: TextStyle(
                          fontSize: sw * 0.05,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFFD32F2F),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: sh * 0.04),

                // Save Button
                BlocBuilder<OrderBloc, OrderState>(
                  builder: (context, state) {
                    final isLoading = state is OrderLoading;
                    return SizedBox(
                      width: double.infinity,
                      height: sh * 0.065,
                      child: ElevatedButton(
                        onPressed: isLoading ? null : _submitForm,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFD32F2F),
                          shape: RoundedRectangleBorder(
                            borderRadius:
                            BorderRadius.circular(sw * 0.03),
                          ),
                        ),
                        child: isLoading
                            ? const CircularProgressIndicator(
                            color: Colors.white)
                            : Text(
                          'Save Order',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: sw * 0.045,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      context.read<OrderBloc>().add(
        AddOrder(
          customerName: _nameController.text.trim(),
          phoneNumber: _phoneController.text.trim(),
          serviceType: _selectedService!,
          numberOfItems: int.parse(_itemsController.text),
          pricePerItem: double.parse(_priceController.text),
        ),
      );
    }
  }

  // Helper: Label فوق كل حقل
  Widget _buildLabel(String text, double sw) {
    return Padding(
      padding: EdgeInsets.only(bottom: sw * 0.02),
      child: Text(
        text,
        style: TextStyle(
          fontSize: sw * 0.037,
          fontWeight: FontWeight.w600,
          color: Colors.black87,
        ),
      ),
    );
  }

  // Helper: TextField موحّد
  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required double sw,
    required double sh,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    String? Function(String?)? validator,
    void Function(String)? onChanged,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      onChanged: onChanged,
      validator: validator,
      style: TextStyle(fontSize: sw * 0.037),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle:
        TextStyle(color: Colors.grey, fontSize: sw * 0.035),
        filled: true,
        fillColor: Colors.white,
        contentPadding: EdgeInsets.symmetric(
          horizontal: sw * 0.04,
          vertical: sh * 0.018,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(sw * 0.03),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(sw * 0.03),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(sw * 0.03),
          borderSide: const BorderSide(color: Color(0xFFD32F2F)),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(sw * 0.03),
          borderSide: const BorderSide(color: Colors.red),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(sw * 0.03),
          borderSide: const BorderSide(color: Colors.red),
        ),
      ),
    );
  }
}
